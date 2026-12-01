import { createClient } from "npm:@supabase/supabase-js@2.49.4";
const cors={"Access-Control-Allow-Origin":"https://gregorymor.github.io","Access-Control-Allow-Headers":"authorization, apikey, content-type, x-client-info","Access-Control-Allow-Methods":"POST, OPTIONS","Vary":"Origin"};
const reply=(body:unknown,status=200)=>new Response(JSON.stringify(body),{status,headers:{...cors,"Content-Type":"application/json","Cache-Control":"no-store"}});
Deno.serve(async(req)=>{
 if(req.method==="OPTIONS")return new Response(null,{status:204,headers:cors});
 if(req.method!=="POST")return reply({error:"Método no permitido"},405);
 try{
 const url=Deno.env.get("SUPABASE_URL"), key=Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
 if(!url||!key)return reply({error:"Servicio no configurado"},503);
 const token=req.headers.get("Authorization")?.match(/^Bearer (.+)$/i)?.[1];
 if(!token)return reply({error:"Acceso requerido"},401);
 const db=createClient(url,key,{auth:{persistSession:false,autoRefreshToken:false}});
 const {data:{user},error}=await db.auth.getUser(token);
 if(error||!user||user.app_metadata?.app_role!=="admin")return reply({error:"Acceso no autorizado"},403);
 const body=await req.json();
 if(body.action==="invite"){
 const email=typeof body.email==="string"?body.email.trim().toLowerCase():"";
 if(email.length>254||!/^\S+@\S+\.\S+$/.test(email))return reply({error:"Correo inválido"},400);
 const {data,error}=await db.auth.admin.inviteUserByEmail(email);
 if(error||!data.user)return reply({error:"No se pudo enviar la invitación. Revisa si la cuenta existe."},400);
 const {error:roleError}=await db.auth.admin.updateUserById(data.user.id,{app_metadata:{app_role:"abogado"}});
 if(roleError)return reply({error:"Invitación enviada, pero el rol no se confirmó. Requiere revisión administrativa."},500);
 return reply({ok:true,id:data.user.id});
 }
 return reply({error:"Operación no admitida"},400);
 }catch{return reply({error:"No se pudo confirmar la operación"},500);}
});
