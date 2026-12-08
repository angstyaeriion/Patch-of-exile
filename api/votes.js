const {randomUUID}=require('node:crypto');
const ids=new Set(require('../patch-ids.json'));
module.exports=async(req,res)=>{
 res.setHeader('Cache-Control','no-store');
 if(!['GET','POST'].includes(req.method))return res.status(405).end();
 let voter=(req.headers.cookie||'').match(/(?:^|;\s*)atlas_voter=([a-f0-9-]{36})(?:;|$)/)?.[1];
 if(!voter){voter=randomUUID();res.setHeader('Set-Cookie',`atlas_voter=${voter}; Path=/; HttpOnly; Secure; SameSite=Strict; Max-Age=31536000`)}
 const url=process.env.SUPABASE_URL,key=process.env.SUPABASE_SERVICE_ROLE_KEY;
 if(!url||!key)return res.status(503).json({error:'Database not configured'});
 try{
 let args={p_voter:voter},fn='atlas_snapshot';
 if(req.method==='POST'){
 if(req.headers.origin!==`https://${req.headers.host}`)return res.status(403).end();
 const {id,reaction}=req.body||{};if(!ids.has(id)||![null,'Happy','Sad','Thoughtful'].includes(reaction))return res.status(400).end();
 fn='atlas_cast';args={...args,p_patch:id,p_reaction:reaction};}
 const r=await fetch(`${url}/rest/v1/rpc/${fn}`,{method:'POST',headers:{apikey:key,Authorization:`Bearer ${key}`,'Content-Type':'application/json'},body:JSON.stringify(args)});
 if(!r.ok)return res.status(503).json({error:'Database request failed'});const snapshot=await r.json();return res.status(200).json({totals:snapshot.totals,mine:snapshot.mine});
 }catch(e){return res.status(503).json({error:'Database unavailable'})}
};
