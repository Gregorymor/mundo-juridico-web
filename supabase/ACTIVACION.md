# Activación de Mundo Jurídico
## Supabase
1. Ejecutar auditoria-previa.sql en SQL Editor. Revisar columnas, restricciones y RLS antes de modificar tablas.
2. Confirmar permisos con dos cuentas ficticias de abogado y una de administrador. Comprobar que un abogado no puede leer ni descargar archivos de otro.
## Sofi
1. Crear la Edge Function aie usando functions/aie/index.ts.
2. Configurar secretos OPENAI_API_KEY y SOFI_MODEL (modelo disponible en la cuenta API). No incluir claves en GitHub ni en el navegador.
3. Mantener SOFI_PILOT_ENABLED=false hasta revisar autenticación, límites de consumo y presupuesto del proveedor. Incorporar limitación persistente de solicitudes antes de habilitar.
4. Probar únicamente consultas ficticias desde la cuenta administradora. Confirmar rechazo de cuentas sin autorización y ausencia de claves en respuestas.
5. Verificar respuestas contra fuentes oficiales. El servicio actual no tiene recuperación automática de normativa.
## Criterios de entrega
- Persistencia de clientes, expedientes, agenda, tareas y escritos tras cerrar sesión.
- Clasificación por materia, incluida Mediación.
- Documentos privados con pruebas de acceso cruzado, carga y descarga.
- Sofi operativa con límites de consumo y fuentes verificables.
- Exportación Word/PDF y pruebas en Safari y escritorio.
- No utilizar datos reales hasta completar las pruebas.
