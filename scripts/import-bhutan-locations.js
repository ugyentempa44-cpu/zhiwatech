require('dotenv').config();
const { createClient } = require('@supabase/supabase-js');
const url=process.env.SUPABASE_URL;
const key=process.env.SUPABASE_SERVICE_ROLE_KEY||process.env.SUPABASE_SECRET_KEY;
if(!url||!key) throw new Error('Set SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY/SUPABASE_SECRET_KEY in .env');
const db=createClient(url,key,{auth:{persistSession:false,autoRefreshToken:false}});
const DATA_URL='https://raw.githubusercontent.com/open-admin-data/bhutan-administrative-divisions/main/data/all-flat.json';
const text=v=>typeof v==='string'?v.trim():'';
(async()=>{
 const response=await fetch(DATA_URL);
 if(!response.ok) throw new Error(`Dataset download failed: ${response.status}`);
 const records=await response.json();
 const districts=records.filter(x=>Number(x.level)===1);
 const subdistricts=records.filter(x=>Number(x.level)===2);
 for(const [index,d] of districts.entries()){
  const row={external_id:d.id,name:text(d.name?.en),name_dz:text(d.name?.local)||null,slug:text(d.name?.slug)||null,code:text(d.code?.id)||null,latitude:d.geo?.lat?Number(d.geo.lat):null,longitude:d.geo?.lon?Number(d.geo.lon):null,source_url:text(d.source_url)||null,sort_order:index+1,active:true};
  const {error}=await db.from('dzongkhags').upsert(row,{onConflict:'external_id'});if(error)throw error;
 }
 const {data:stored,error:de}=await db.from('dzongkhags').select('id,external_id');if(de)throw de;
 const ids=new Map(stored.map(x=>[x.external_id,x.id]));
 for(const g of subdistricts){
  const parentExternal=text(g.parent?.id);const districtId=ids.get(parentExternal);if(!districtId){console.warn('Missing parent',g.id,parentExternal);continue}
  const row={external_id:g.id,dzongkhag_id:districtId,name:text(g.name?.en),name_dz:text(g.name?.local)||null,slug:text(g.name?.slug)||null,postal_codes:Array.isArray(g.zip_codes)?g.zip_codes:[],latitude:g.geo?.lat?Number(g.geo.lat):null,longitude:g.geo?.lon?Number(g.geo.lon):null,source_url:text(g.source_url)||null,active:true};
  const {error}=await db.from('gewogs').upsert(row,{onConflict:'external_id'});if(error)throw error;
 }
 const [{count:dc},{count:gc}]=await Promise.all([db.from('dzongkhags').select('*',{count:'exact',head:true}),db.from('gewogs').select('*',{count:'exact',head:true})]);
 console.log(`Import complete: ${dc} Dzongkhags, ${gc} Gewogs.`);
})().catch(error=>{console.error(error);process.exit(1)});
