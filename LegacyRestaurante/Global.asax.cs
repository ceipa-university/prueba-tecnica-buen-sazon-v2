using System;

namespace LegacyRestaurante
{
    public class Global : System.Web.HttpApplication
    {
        protected void Application_Start(object sender, EventArgs e)
        {
            // Don Carlos: "esto inicializa la base de datos si no existe"
            // Nota: nunca se implementó bien, toca crear las tablas a mano
        }

        protected void Application_Error(object sender, EventArgs e)
        {
            // TODO: implementar logging... algún día
            Exception ex = Server.GetLastError();
            // Por ahora solo lo escribimos en el event log de Windows... que nadie revisa
            System.Diagnostics.EventLog.WriteEntry("El Buen Sazón", ex.ToString(), System.Diagnostics.EventLogEntryType.Error);
        }
    }
}
