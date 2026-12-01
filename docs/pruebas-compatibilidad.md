# Validación de Mundo Jurídico

Sofi queda fuera del alcance de esta fase.

## Matriz de navegadores
- Safari en iPhone y macOS.
- Chrome en iPhone, Android, Windows y macOS.
- Edge en Windows.
- Firefox en escritorio.

## Pruebas por navegador
- [ ] Navegación pública y diseño a 390, 768, 1280 y 1920 píxeles.
- [ ] Inicio y cierre de sesión con cuentas ficticias autorizadas.
- [ ] Biblioteca: búsqueda con y sin tildes y filtro por materia.
- [ ] Clientes, agenda y tareas: crear, editar, eliminar registros ficticios.
- [ ] Expedientes: buscar, actualizar estado y comprobar asignaciones.
- [ ] Documentos: cargar y descargar archivos ficticios.
- [ ] Escritos: guardar, abrir y eliminar borradores; descargar DOCX y TXT; imprimir o guardar PDF A4.
- [ ] Comprobar archivos exportados en Word o lector PDF.

## Seguridad (servidor)
- [ ] Abogado A no puede leer ni modificar registros o expedientes no asignados del abogado B, incluso mediante solicitudes directas a la API.
- [ ] Usuario sin rol autorizado no puede acceder a datos privados.
- [ ] Verificar políticas RLS y almacenamiento privado, expiración y cierre de sesión.

No introducir datos reales hasta superar las pruebas. Estado inicial: pendientes de ejecución en navegadores y cuentas de prueba; la revisión de sintaxis no equivale a una prueba funcional.
