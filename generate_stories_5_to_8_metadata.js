const fs=require('fs'),p=require('path');
const w=(f,c)=>{fs.mkdirSync(p.dirname(f),{recursive:true});fs.writeFileSync(f,c.trimStart(),'utf8');console.log('Created:',f);};

