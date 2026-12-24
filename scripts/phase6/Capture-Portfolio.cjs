// Real Edge viewports from isolated local fixture. No cookies, password or page HTML emitted.
const assert=require('node:assert/strict');
const crypto=require('node:crypto');
const {chromium}=require(process.env.CRAI_PLAYWRIGHT_DIR);
const base=new URL(process.env.CRAI_TEST_BASE);
assert.equal(base.href,'http://localhost:54821/');
assert.equal(process.env.CRAI_PORTFOLIO_CAPTURE,'1');
const pwd=process.env.CRAI_TEST_PASSWORD;
const url=p=>new URL(p,base).href;
const captures=[];
async function screenshot(page,name){
  const data=await page.screenshot({type:'jpeg',quality:58,animations:'disabled',caret:'hide'});
  assert.ok(data.length>1000 && data.length<180000);
  captures.push({name,data});
}
async function login(page,user){
  await page.locator('#Usuario').fill(user);
  await page.locator('#Password').fill(pwd);
  await Promise.all([page.waitForURL(/\/Libro(?:\/Index)?/),page.locator('button[type=submit]').click()]);
}
async function catalog(page){
  const r=await page.goto(url('/Libro/Index?searchString=Muestra%20CRAI'),{waitUntil:'load'});
  assert.equal(r.status(),200);
  assert.equal(await page.locator('.book-card').count(),5);
  assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+2));
}
(async()=>{
 const browser=await chromium.launch({channel:'msedge',headless:true});
 try{
  for(const [name,viewport,user] of [['desktop',{width:1280,height:900},'crai_fixture'],['mobile',{width:390,height:844},'crai_reader']]){
   const context=await browser.newContext({viewport,locale:'es-PE'});
   await context.route('**/*',r=>new URL(r.request().url()).origin===base.origin?r.continue():r.abort());
   const page=await context.newPage();
   const r=await page.goto(url('/Usuario/Login'),{waitUntil:'load'});
   assert.equal(r.status(),200);
   assert.equal(await page.locator('#Usuario').inputValue(),'');
   assert.equal(await page.locator('#Password').inputValue(),'');
   if(name==='desktop') await screenshot(page,'login');
   await login(page,user);
   await catalog(page);
   if(name==='desktop'){
    await screenshot(page,'catalog');
    const book=page.locator('.book-card').filter({hasText:'P600001'});
    await Promise.all([page.waitForURL(/\/Venta\/VerCarrito/),book.locator('button[type=submit]').click()]);
    assert.ok(await page.locator('tbody').innerText().then(x=>x.includes('P600001')));
    await screenshot(page,'cart');
   }else{
    assert.equal(await page.locator('a[href*="/Libro/Importar"]').count(),0);
    await screenshot(page,'mobile');
   }
   await context.close();
  }
  assert.equal(captures.length,4);
  for(const {name,data} of captures){
    const payload=data.toString('base64'),chunks=payload.match(/.{1,1600}/g);
    console.log('CRAI_CAPTURE_META '+name+' '+data.length+' '+crypto.createHash('sha256').update(data).digest('hex'));
    chunks.forEach((chunk,i)=>console.log('CRAI_CAPTURE '+name+' '+(i+1)+'/'+chunks.length+' '+chunk));
  }
 }finally{await browser.close();}
})().catch(e=>{console.error('CRAI_CAPTURE_FAILURE='+e.name);process.exitCode=1;});
