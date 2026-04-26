using System;
using System.Data.SqlClient;
using System.Configuration;

namespace LegacyRestaurante
{
    // TODO: esto lo hizo Don Carlos en 2012 y nadie lo ha tocado desde entonces
    // OJO: la conexión se abre y cierra en cada método, a veces se queda abierta
    public class DatabaseHelper
    {
        public static string ConnectionString
        {
            get
            {
                return ConfigurationManager.ConnectionStrings["RestauranteDB"].ConnectionString;
            }
        }

        public static SqlConnection GetConnection()
        {
            SqlConnection conn = new SqlConnection(ConnectionString);
            conn.Open();
            return conn;
        }

        // Este método lo usamos para todo... sí, para TODO
        public static SqlDataReader ExecuteReader(string query)
        {
            SqlConnection conn = GetConnection();
            SqlCommand cmd = new SqlCommand(query, conn);
            // CommandBehavior.CloseConnection para que cierre cuando se cierre el reader
            return cmd.ExecuteReader(System.Data.CommandBehavior.CloseConnection);
        }

        public static int ExecuteNonQuery(string query)
        {
            SqlConnection conn = GetConnection();
            SqlCommand cmd = new SqlCommand(query, conn);
            int result = cmd.ExecuteNonQuery();
            conn.Close();
            return result;
        }

        public static object ExecuteScalar(string query)
        {
            SqlConnection conn = GetConnection();
            SqlCommand cmd = new SqlCommand(query, conn);
            object result = cmd.ExecuteScalar();
            conn.Close();
            return result;
        }
    }
}
