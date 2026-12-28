// Only synthetic local IIS endpoints. No external target or payment.
const assert=require('node:assert/strict');
const {performance}=require('node:perf_hooks');
const {request}=require(process.env.CRAI_PLAYWRIGHT_DIR);
const endpoints=['http://localhost:54821','http://localhost:54822'];
assert.equal(process.env.CRAI_PHASE10,'1');
const password=process.env.CRAI_SOAK_PASSWORD;
const token=html=>{const m=html.match(/<input\b(?=[^>]*\bname="__RequestVerificationToken")(?=[^>]*\bvalue="([^"]+)")[^>]*>/i);assert.ok(m);return m[1];};
const mark=(name,value)=>console.log('CRAI_EVIDENCE T25_'+name+'='+value);
(async()=>{
 const contexts=[],times=[],ids=new Set();
 try{
  for(let i=0;i<6;i++){
   const ctx=await request.newContext({timeout:15000});contexts.push(ctx);
   const base=endpoints[i%2];
   const page=await ctx.get(base+'/Usuario/Login');
   assert.equal(page.status(),200);
   const login=await ctx.post(base+'/Usuario/Login',{form:{Usuario:'crai_multi',Password:password,__RequestVerificationToken:token(await page.text())}});
   assert.match(login.url(),/\/Libro(?:\/Index)?$/);
  }
  const started=performance.now(),end=started+60000;
  await Promise.all(contexts.map(async(ctx,i)=>{
   let n=0;
   while(performance.now()<end){
    const url=endpoints[(i+n)%2]+'/Libro/Index?searchString=CRAI%20Quality&page='+((n*17+i*67)%400+1);
    const t=performance.now(),r=await ctx.get(url,{maxRedirects:0});
    const html=await r.text();times.push(performance.now()-t);
    assert.equal(r.status(),200);assert.match(html,/CRAI Quality/);
    assert.equal((html.match(/class="card h-100 book-card/g)||[]).length,5);
    const id=r.headers()['x-crai-request-id'];assert.match(id||'',/^[a-f0-9]{32}$/);assert.ok(!ids.has(id));ids.add(id);
    await r.dispose();
    n++;
    await new Promise(resolve=>setTimeout(resolve,250));
   }
  }));
  times.sort((a,b)=>a-b);
  const p95=Math.ceil(times[Math.ceil(times.length*.95)-1]),max=Math.ceil(times[times.length-1]);
  mark('SOAK_SECONDS',Math.floor((performance.now()-started)/1000));mark('SOAK_REQUESTS',times.length);
  mark('SOAK_CLIENTS',contexts.length);mark('SOAK_P95_MS',p95);mark('SOAK_MAX_MS',max);
  assert.ok(times.length>=360 && p95<=3000 && max<=10000);
  mark('SOAK_HTTP','PASS');
 }finally{await Promise.all(contexts.map(c=>c.dispose()));}
})().catch(e=>{console.error('CRAI_SOAK_FAILURE='+e.name);process.exitCode=1;});
