# language: es
@authentication @security
Característica: Seguridad del inicio de sesión
  Como responsable de la tienda
  Quiero que el formulario de login rechace entradas maliciosas sin ejecutarlas
  Para proteger a los clientes frente a inyecciones SQL, XSS y accesos no autorizados

  Antecedentes:
    Dado que Ana abre la página de inicio de sesión

  Esquema del escenario: Entradas maliciosas en el usuario son rechazadas sin ejecutarse (<tipo>)
    Cuando Ana intenta ingresar con el usuario <payload> y la contraseña clave_cualquiera
    Entonces Ana ve el mensaje de error "Username and password do not match any user in this service"
    Y Ana sigue en la página de inicio de sesión
    Y Ana comprueba que no se abrió ningún alert de JavaScript
    Y Ana comprueba que no se inyectaron elementos en la página

    Ejemplos:
      | tipo                | payload                                  |
      | inyección SQL       | ' OR '1'='1' --                          |
      | inyección SQL       | admin'--                                 |
      | inyección SQL       | " OR ""="                                |
      | inyección SQL       | '; DROP TABLE users; --                  |
      | XSS script          | <script>alert('xss')</script>            |
      | XSS imagen          | <img src=x onerror=alert(1)>             |
      | XSS javascript      | javascript:alert(1)                      |
      | caracteres especiales  | !@#$%^&*()_+{}[]:;"'<>,.?/~\| |
      | unicode y emoji     | ñandú 😀 中文                            |
      | solo espacios       | <solo espacios>                          |

  Esquema del escenario: Contraseñas maliciosas con un usuario válido no inician sesión (<tipo>)
    Cuando Ana intenta ingresar con el usuario standard_user y la contraseña <payload>
    Entonces Ana ve el mensaje de error "Username and password do not match any user in this service"
    Y Ana sigue en la página de inicio de sesión
    Y Ana comprueba que no se abrió ningún alert de JavaScript
    Y Ana comprueba que no se inyectaron elementos en la página

    Ejemplos:
      | tipo          | payload                       |
      | inyección SQL | ' OR '1'='1' --               |
      | inyección SQL | admin'--                      |
      | XSS script    | <script>alert('xss')</script> |
      | XSS imagen    | <img src=x onerror=alert(1)>  |

  @smoke
  Escenario: Texto muy largo en usuario y contraseña es rechazado sin romper la página
    Cuando Ana intenta ingresar con el usuario <texto de 500 caracteres> y la contraseña <texto de 500 caracteres>
    Entonces Ana ve el mensaje de error "Username and password do not match any user in this service"
    Y Ana sigue en la página de inicio de sesión
    Y Ana comprueba que no se inyectaron elementos en la página

  Escenario: El campo contraseña oculta lo que se escribe
    Cuando Ana escribe la contraseña secret_sauce sin enviar el formulario
    Entonces Ana comprueba que el campo de contraseña oculta lo que se escribe

  Escenario: Acceder directamente al inventario sin sesión redirige al login
    Cuando Ana abre directamente la página de productos sin iniciar sesión
    Entonces Ana ve el mensaje de error "You can only access '/inventory.html' when you are logged in."
    Y Ana sigue en la página de inicio de sesión
