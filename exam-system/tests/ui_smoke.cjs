// 无浏览器的渲染冒烟检查；不替代布局和真实交互验收。
const fs=require('fs'),vm=require('vm'),assert=require('assert');
const nodes=new Map();
const node=s=>{if(!nodes.has(s))nodes.set(s,{innerHTML:'',textContent:'',style:{},classList:{toggle(){}},addEventListener(){},hidden:false,open:false});return nodes.get(s)};
const sandbox={document:{querySelector:node,querySelectorAll:()=>[],addEventListener(){}},setTimeout(){},clearTimeout(){},URLSearchParams,Date,console};
vm.createContext(sandbox);
let source=fs.readFileSync(__dirname+'/../static/app.js','utf8').replace(/sync\(\);\s*$/,'');
vm.runInContext(source,sandbox);
const base={active:null,config:{period:5,page_size:20,threshold:15,min_bytes:1,max_bytes:20971520,teacher_cleanup:false},exams:[],users:[],audit:[],notices:[],files:[],students:[],count:0,page:1,pages:1,server_time:Date.now()/1000};
let cases=0;
function render(data,code=''){sandbox.fixture=JSON.parse(JSON.stringify({...base,...data}));vm.runInContext(`S=fixture;eid=null;view='exams';${code};renderAll()`,sandbox);const html=node('#app').innerHTML;assert(!html.includes('undefined'));assert(!html.includes('NaN'));cases++;return html}
assert(render({user:null}).includes('学号'));
render({user:null},"loginRole='teacher'");render({user:null},"loginRole='admin'");
const u={id:1,name:'王老师',role:'teacher',is_admin:1,csrf:'token'};
render({user:{id:0,name:'默认管理员',role:'bootstrap',is_admin:1},users:[]});
render({user:u});
for(const state of ['draft','running','closed','cleaned']){
 const e={id:1,name:'程序设计 <script>alert(1)</script>',owner:1,owner_name:'王老师',state,start:Date.now()/1000,total:5,logged:2,submitted:1,downloaded:state==='closed',backed_up:false};
 const html=render({user:u,exam:e,exams:[e]},"eid=1");
 assert(!html.includes('<script>'));assert(html.includes('&lt;script&gt;'));
}
for(const v of ['users','config','audit'])render({user:u},`view='${v}'`);
render({user:{id:2,role:'student',name:'张三',number:'001',class_name:'一班',ip:'127.0.0.2'},exam:{id:1,name:'考试',state:'running'}});
console.log(JSON.stringify({render_cases:cases,xss_escaped:true,browser_layout_verified:false}));
