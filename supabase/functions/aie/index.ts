import { createClient } from "npm:@supabase/supabase-js@2.49.4";
const origin="https://gregorymor.github.io";
const headers={"Access-Control-Allow-Origin":origin,"Access-Control-Allow-Headers":"authorization, x-client-info, apikey, content-type","Access-Control-Allow-Methods":"POST, OPTIONS","Content-Type":"application/json","Cache-Control":"no-store"};
const reply=(status:number,body:unknown)=>new Response(JSON.stringify(body),{status,headers});
Deno.serve(async req=>{
 if(req.method==="OPTIONS")return new Response(null,{status:204,headers});
 if(req.method!=="POST")return reply(405,{error:"Método no permitido"});
 let stage="autenticación";
 try{
 const auth=req.headers.get("Authorization")||"";
 if(!auth.startsWith("Bearer "))return reply(401,{error:"Acceso requerido"});
 const supabase=createClient(Deno.env.get("SUPABASE_URL")!,Deno.env.get("SUPABASE_ANON_KEY")!,{auth:{persistSession:false}});
 const {data:{user},error}=await supabase.auth.getUser(auth.slice(7));
 // Pilot restricted to administrator until durable rate limits and access tests exist.
 if(error||!user||user.app_metadata?.app_role!=="admin")return reply(403,{error:"Prueba reservada al administrador"});
 if(Deno.env.get("SOFI_PILOT_ENABLED")!=="true")return reply(503,{error:"Prueba deshabilitada"});
 stage="lectura de consulta";
 const raw=await req.text();if(raw.length>20000)return reply(413,{error:"Consulta demasiado extensa"});
 const {question}=JSON.parse(raw);
 if(typeof question!=="string"||!question.trim()||question.length>4000)return reply(400,{error:"Consulta inválida"});
 stage="configuración";
 const key=Deno.env.get("OPENAI_API_KEY"),model=Deno.env.get("SOFI_MODEL");
 if(!key||!model)return reply(503,{error:"Servicio sin configurar"});
 stage="control de consumo";
 const scoped=createClient(Deno.env.get("SUPABASE_URL")!,Deno.env.get("SUPABASE_ANON_KEY")!,{global:{headers:{Authorization:auth}},auth:{persistSession:false}});
 const quota=await scoped.rpc("sofi_reservar_consulta");
 if(quota.error)return reply(503,{error:"Control de consumo no disponible"});
 if(quota.data!==true)return reply(429,{error:"Límite diario alcanzado"});
 stage="conexión con proveedor";
 const response=await fetch("https://api.openai.com/v1/responses",{method:"POST",headers:{"Authorization":"Bearer "+key,"Content-Type":"application/json"},body:JSON.stringify({model,store:false,max_output_tokens:900,instructions:"Eres Sofi, asistente de investigación jurídica ecuatoriana. Solo consultas ficticias y educativas. No inventes artículos, jurisprudencia ni citas. No afirmes haber consultado fuentes externas. Distingue información general de normas verificadas; recomienda contrastar con fuentes oficiales y revisión profesional. No solicites datos personales.",input:question}),signal:AbortSignal.timeout(30000)});
 if(!response.ok)return reply(502,{error:"Proveedor no disponible"});
 stage="lectura de respuesta";
 const data=await response.json();const answer=(data.output??[]).flatMap((x:any)=>x.content??[]).filter((x:any)=>x.type==="output_text").map((x:any)=>x.text).join("\n");
 return reply(200,{answer:answer||"Sin respuesta disponible."});
 }catch{console.error("Sofi: fallo en "+stage);return reply(500,{error:"No se pudo procesar la consulta: "+stage});}
});
