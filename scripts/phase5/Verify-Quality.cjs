// Isolated synthetic dataset and local IIS only. Never send traffic to deployed services.
const assert=require('node:assert/strict');
const {performance}=require('node:perf_hooks');
const {chromium,request}=require(process.env.CRAI_PLAYWRIGHT_DIR);
const base=new URL(process.env.CRAI_TEST_BASE);
assert.equal(base.href,'http://localhost:54821/');
const pwd=process.env.CRAI_TEST_PASSWORD;
const url=(p)=>new URL(p,base).href;
const mark=(k,v='PASS')=>console.log('CRAI_EVIDENCE T19_'+k+'='+v);
const token=(html)=>{const m=html.match(/<input\b(?=[^>]*\bname="__RequestVerificationToken")(?=[^>]*\bvalue="([^"]+)")[^>]*>/i);assert.ok(m);return m[1];};
const requestId=(r)=>{const id=r.headers()['x-crai-request-id'];assert.match(id||'',/^[a-f0-9]{32}$/);return id;};
const search=(page)=>url('/Libro/Index?searchString=CRAI%20Quality&page='+page);
(async()=>{
 const contexts=[];
 try {
  for(let i=0;i<6;i++){
   const ctx=await request.newContext({timeout:15000});contexts.push(ctx);
   const login=await ctx.get(url('/Usuario/Login'),{maxRedirects:0});
   assert.equal(login.status(),200);
   const reply=await ctx.post(url('/Usuario/Login'),{form:{Usuario:'crai_reader',Password:pwd,__RequestVerificationToken:token(await login.text())}});
   assert.equal(reply.status(),200);assert.match(reply.url(),/\/Libro(?:\/Index)?$/);
  }
  const samples=[],ids=new Set();
  const start=performance.now();
  await Promise.all(contexts.map(async(ctx,client)=>{
   for(let i=0;i<20;i++){
    const p=(client*67+i*17)%400+1;
    const s=performance.now();
    const r=await ctx.get(search(p),{maxRedirects:0});
    const html=await r.text();samples.push(performance.now()-s);
    assert.equal(r.status(),200);assert.match(html,/CRAI Quality/);
    assert.equal((html.match(/class="card h-100 book-card/g)||[]).length,5);
    const id=requestId(r);assert.ok(!ids.has(id));ids.add(id);
   }
  }));
  samples.sort((a,b)=>a-b);
  const p95=Math.ceil(samples[Math.ceil(samples.length*.95)-1]),max=Math.ceil(samples[samples.length-1]);
  mark('LOAD_REQUESTS',samples.length);mark('LOAD_CLIENTS',contexts.length);mark('LOAD_P95_MS',p95);mark('LOAD_MAX_MS',max);mark('LOAD_WALL_MS',Math.ceil(performance.now()-start));
  assert.equal(samples.length,120);assert.ok(p95<=3000 && max<=10000,'Laboratory performance threshold exceeded');
  mark('LOAD_HTTP');
  const ctx=contexts[0];
  const first=await ctx.get(search(1)),last=await ctx.get(search(400));
  assert.match(await first.text(),/Q000001/);assert.match(await last.text(),/Q002000/);
  const bad=await ctx.post(url('/Venta/AgregarCarrito'),{form:{codigo:'Q000001',cantidad:'1'},maxRedirects:0,headers:{'X-Crai-Request-Id':'untrusted'}});
  assert.equal(bad.status(),400);const id=requestId(bad);assert.ok((await bad.text()).includes(id));assert.ok(!ids.has(id));
  mark('CORRELATION');
 }finally{await Promise.all(contexts.map(c=>c.dispose()));}
 const browser=await chromium.launch({channel:'msedge',headless:true});
 try{
  const context=await browser.newContext({viewport:{width:390,height:844},locale:'es-PE'});
  await context.route('**/*',r=>new URL(r.request().url()).origin===base.origin?r.continue():r.abort());
  const page=await context.newPage();
  await page.goto(url('/Usuario/Login'),{waitUntil:'load'});
  assert.equal(await page.locator('html').getAttribute('lang'),'es');
  assert.equal(await page.getByRole('heading',{level:1}).count(),1);
  await page.keyboard.press('Tab');assert.equal(await page.locator(':focus').getAttribute('id'),'Usuario');
  await page.keyboard.press('Tab');assert.equal(await page.locator(':focus').getAttribute('id'),'Password');
  await page.locator('#Usuario').fill('crai_fixture');
  await page.locator('#Password').fill(pwd);
  await Promise.all([page.waitForURL(/\/Libro(?:\/Index)?/),page.getByRole('button',{name:'Ingresar'}).click()]);
  await page.goto(search(200),{waitUntil:'load'});
  assert.equal(await page.locator('html').getAttribute('lang'),'es');
  assert.equal(await page.getByRole('main').count(),1);
  assert.equal(await page.getByRole('heading',{level:1}).count(),1);
  assert.equal(await page.getByRole('navigation',{name:'Paginación del catálogo'}).count(),1);
  assert.equal(await page.locator('[aria-current=page]').innerText(),'200');
  assert.ok(await page.locator('.pagination a').count()<=9);
  assert.equal(await page.locator('.book-card').count(),5);
  assert.equal(await page.locator('#metric-results').innerText(),'2000');
  assert.equal(await page.locator('#metric-page').innerText(),'5');
  assert.equal(await page.getByRole('link',{name:/Ver detalle de CRAI Quality/}).count(),5);
  assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+2));
  mark('PAGINATION');
  await page.keyboard.press('Tab');
  assert.equal(await page.locator(':focus').innerText(),'Saltar al contenido');
  await page.keyboard.press('Enter');
  assert.equal(await page.locator(':focus').getAttribute('id'),'main-content');
  mark('KEYBOARD_ACCESSIBILITY');
  await context.close();
 }finally{await browser.close();}
})().catch(e=>{console.error('CRAI_QUALITY_FAILURE='+e.name);process.exitCode=1;});
