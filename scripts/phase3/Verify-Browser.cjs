// Run only in disposable CI against localhost; block all external network requests.
const assert = require('node:assert/strict');
const {chromium}=require(process.env.CRAI_PLAYWRIGHT_DIR);
const base=new URL(process.env.CRAI_TEST_BASE);
assert.equal(base.hostname,'localhost');
assert.equal(base.protocol,'http:');
const password=process.env.CRAI_TEST_PASSWORD;
const state=(name)=>console.log('CRAI_EVIDENCE '+name+'=PASS');
(async()=>{
 const browser=await chromium.launch({channel:'msedge',headless:true});
 try {
  for(const [name,viewport,user] of [['DESKTOP',{width:1280,height:800},'crai_fixture'],['MOBILE',{width:390,height:844},'crai_reader']]){
   const context=await browser.newContext({viewport,locale:'es-PE'});
   await context.route('**/*',route=>new URL(route.request().url()).origin===base.origin?route.continue():route.abort());
   const page=await context.newPage(); const errors=[];
   page.on('pageerror',e=>errors.push(e.name));
   const login=await page.goto(new URL('/Usuario/Login',base).href,{waitUntil:'load'});
   assert.equal(login.status(),200);
   assert.equal(await page.evaluate(()=>jQuery.fn.jquery),'3.7.0');
   assert.equal(await page.evaluate(()=>typeof jQuery.validator),'function');
   const js=await context.request.get(new URL('/Scripts/jquery.validate.min.js',base).href);
   assert.equal(js.status(),200);
   assert.match(await js.text(),/jQuery Validation Plugin - v1\.21\.0/);
   const sources=await page.locator('script[src]').evaluateAll(nodes=>nodes.map(n=>new URL(n.src).origin));
   assert.ok(sources.every(x=>x===base.origin),'Login JavaScript is not local');
   await page.locator('button[type=submit]').click();
   await page.locator('[data-valmsg-for=Usuario].field-validation-error').waitFor({state:'visible'});
   assert.match(page.url(),/\/Usuario\/Login/);
   assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth <= innerWidth+2),'login horizontal overflow');
   const loginImage=await page.screenshot(); assert.ok(loginImage.length>1000);
   await page.locator('#Usuario').fill(user);await page.locator('#Password').fill(password);
   await Promise.all([page.waitForURL(/\/Libro(?:\/Index)?/),page.locator('button[type=submit]').click()]);
   await page.locator('input[name=searchString]').waitFor();
   const catalogScripts=await page.locator('script[src]').evaluateAll(nodes=>nodes.map(n=>new URL(n.src).origin));
   assert.ok(catalogScripts.every(x=>x===base.origin),'Catalog JavaScript is not local');
   assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth <= innerWidth+2),'catalog horizontal overflow');
   const styles=await page.locator('link[rel="stylesheet"]').evaluateAll(nodes=>nodes.map(n=>new URL(n.href).origin));
   assert.ok(styles.every(x=>x===base.origin),'Catalog styles must be local');
   const cards=page.locator('.book-card');
   assert.equal(Number(await page.locator('#metric-page').innerText()),await cards.count());
   assert.equal(Number(await page.locator('#metric-low').innerText()),await page.locator('[data-stock-state=low]').count());
   assert.equal(Number(await page.locator('#metric-empty').innerText()),await page.locator('[data-stock-state=empty]').count());
   assert.ok(Number(await page.locator('#metric-results').innerText())>=await cards.count());
   await page.locator('input[name=searchString]').fill('CRAI-NO-MATCH-F8-9E27');
   await Promise.all([page.waitForURL(/searchString=/),page.getByRole('button',{name:'Buscar',exact:true}).click()]);
   assert.equal(await page.locator('#metric-results').innerText(),'0');
   assert.equal(await page.locator('.book-card').count(),0);
   assert.equal(await page.getByRole('heading',{name:'No hay recursos en esta página'}).count(),1);
   await page.getByRole('link',{name:'Limpiar búsqueda'}).click();
   await page.locator('.book-card').first().waitFor();
   state('T21_CATALOG_'+name);
   const catalogImage=await page.screenshot(); assert.ok(catalogImage.length>1000);
   if(name==='MOBILE'){
    assert.equal(await page.locator('a[href*="/Libro/Importar"]').count(),0);
    assert.equal(await page.locator('a[href*="/Libro/Exportar"]').count(),0);
    assert.equal(await page.locator('a[href*="/Libro/Crear"],a[href*="/Libro/Editar"],a[href*="/Libro/Eliminar"]').count(),0);
    await page.locator('.navbar-toggler').click();
    await page.locator('button:has-text("Cerrar Sesión")').waitFor({state:'visible'});
   }else{
    assert.equal(await page.getByRole('link',{name:'+ Nuevo Libro'}).count(),1);
    await page.setViewportSize({width:320,height:800});
    assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+2),'admin 320px overflow');
    await page.setViewportSize(viewport);
    await page.goto(new URL('/Libro/Crear',base).href,{waitUntil:'load'});
    assert.equal(await page.evaluate(()=>typeof jQuery.validator),'function');
    await page.locator('input[type=submit][value=Guardar]').click();
    await page.locator('[data-valmsg-for=CodigoLibro].field-validation-error').waitFor({state:'visible'});
    assert.match(page.url(),/\/Libro\/Crear/);
   }
   assert.equal(errors.length,0,'Page JavaScript exception');
   await context.close();
   state('T17_BROWSER_'+name);
  }
 } finally{await browser.close();}
})().catch(e=>{console.error('CRAI_BROWSER_FAILURE='+e.name+' '+String(e.message).slice(0,160));process.exitCode=1;});
