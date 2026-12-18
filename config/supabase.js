const {createClient}=require('@supabase/supabase-js');
const read=(...names)=>names.map(n=>process.env[n]?.trim()).find(Boolean)||'';
const url=read('SUPABASE_URL'),publicKey=read('SUPABASE_ANON_KEY','SUPABASE_PUBLISHABLE_KEY'),serverKey=read('SUPABASE_SERVICE_ROLE_KEY','SUPABASE_SECRET_KEY');
const missing=[];if(!url)missing.push('SUPABASE_URL');if(!publicKey)missing.push('SUPABASE_ANON_KEY or SUPABASE_PUBLISHABLE_KEY');if(!serverKey)missing.push('SUPABASE_SERVICE_ROLE_KEY or SUPABASE_SECRET_KEY');if(missing.length)throw new Error('Missing Supabase environment variables: '+missing.join(', '));
try{const u=new URL(url);if(u.protocol!=='https:')throw new Error()}catch{throw new Error('SUPABASE_URL must be a valid https URL')}
const opts={auth:{persistSession:false,autoRefreshToken:false,detectSessionInUrl:false}};module.exports={anon:createClient(url,publicKey,opts),admin:createClient(url,serverKey,opts)};