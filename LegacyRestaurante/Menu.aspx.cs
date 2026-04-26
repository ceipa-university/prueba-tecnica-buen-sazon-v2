using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;

namespace LegacyRestaurante
{
    public partial class Menu : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                CargarMenu();
            }
        }

        private void CargarMenu()
        {
            try
            {
                string filtro = ddlFiltroCategoria.SelectedValue;
                string query = "SELECT id, nombre, descripcion, precio, categoria, disponible FROM platos";

                // OJO: concatenación directa, Don Carlos decía que "es interno, no pasa nada"
                if (!string.IsNullOrEmpty(filtro))
                {
                    query += " WHERE categoria = '" + filtro + "'";
                }

                query += " ORDER BY categoria, nombre";

                DataTable dt = new DataTable();
                SqlDataReader reader = DatabaseHelper.ExecuteReader(query);
                dt.Load(reader);

                gvMenu.DataSource = dt;
                gvMenu.DataBind();
            }
            catch (Exception ex)
            {
                lblError.Text = "Error cargando menú: " + ex.Message;
                lblError.Visible = true;
            }
        }

        protected void btnGuardar_Click(object sender, EventArgs e)
        {
            try
            {
                // Validación básica... muy básica
                if (string.IsNullOrEmpty(txtNombre.Text))
                {
                    lblError.Text = "El nombre es obligatorio";
                    lblError.Visible = true;
                    return;
                }

                decimal precio;
                if (!decimal.TryParse(txtPrecio.Text, out precio) || precio <= 0)
                {
                    lblError.Text = "El precio debe ser un número mayor a 0";
                    lblError.Visible = true;
                    return;
                }

                // Revisar si el nombre ya existe (menos para el mismo plato en edición)
                string checkQuery = "SELECT COUNT(*) FROM platos WHERE nombre = '" + txtNombre.Text.Replace("'", "''") + "'";
                int platoId = Convert.ToInt32(hdnPlatoId.Value);
                if (platoId > 0)
                {
                    checkQuery += " AND id != " + platoId;
                }

                int existe = Convert.ToInt32(DatabaseHelper.ExecuteScalar(checkQuery));
                if (existe > 0)
                {
                    lblError.Text = "Ya existe un plato con ese nombre";
                    lblError.Visible = true;
                    return;
                }

                string query;
                if (platoId > 0)
                {
                    // EDITAR
                    query = "UPDATE platos SET " +
                        "nombre = '" + txtNombre.Text.Replace("'", "''") + "', " +
                        "descripcion = '" + txtDescripcion.Text.Replace("'", "''") + "', " +
                        "precio = " + precio.ToString(System.Globalization.CultureInfo.InvariantCulture) + ", " +
                        "categoria = '" + ddlCategoria.SelectedValue + "', " +
                        "disponible = " + (chkDisponible.Checked ? "1" : "0") + ", " +
                        "fecha_actualizacion = GETDATE() " +
                        "WHERE id = " + platoId;
                }
                else
                {
                    // CREAR
                    query = "INSERT INTO platos (nombre, descripcion, precio, categoria, disponible, fecha_creacion, fecha_actualizacion) " +
                        "VALUES ('" + txtNombre.Text.Replace("'", "''") + "', " +
                        "'" + txtDescripcion.Text.Replace("'", "''") + "', " +
                        precio.ToString(System.Globalization.CultureInfo.InvariantCulture) + ", " +
                        "'" + ddlCategoria.SelectedValue + "', " +
                        (chkDisponible.Checked ? "1" : "0") + ", " +
                        "GETDATE(), GETDATE())";
                }

                DatabaseHelper.ExecuteNonQuery(query);
                LimpiarFormulario();
                CargarMenu();
            }
            catch (Exception ex)
            {
                lblError.Text = "Error guardando: " + ex.Message;
                lblError.Visible = true;
            }
        }

        protected void gvMenu_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            int id = Convert.ToInt32(e.CommandArgument);

            try
            {
                if (e.CommandName == "Editar")
                {
                    // Cargar datos del plato en el formulario
                    string query = "SELECT * FROM platos WHERE id = " + id;
                    SqlDataReader reader = DatabaseHelper.ExecuteReader(query);

                    if (reader.Read())
                    {
                        hdnPlatoId.Value = id.ToString();
                        txtNombre.Text = reader["nombre"].ToString();
                        txtDescripcion.Text = reader["descripcion"].ToString();
                        txtPrecio.Text = Convert.ToDecimal(reader["precio"]).ToString("F2");
                        ddlCategoria.SelectedValue = reader["categoria"].ToString();
                        chkDisponible.Checked = Convert.ToBoolean(reader["disponible"]);

                        lblFormTitle.Text = "Editando: " + reader["nombre"].ToString();
                        btnCancelar.Visible = true;
                    }
                    reader.Close();
                }
                else if (e.CommandName == "Toggle")
                {
                    // Cambiar disponibilidad
                    string query = "UPDATE platos SET disponible = CASE WHEN disponible = 1 THEN 0 ELSE 1 END, " +
                        "fecha_actualizacion = GETDATE() WHERE id = " + id;
                    DatabaseHelper.ExecuteNonQuery(query);
                    CargarMenu();
                }
                else if (e.CommandName == "Eliminar")
                {
                    // Verificar que no tenga pedidos asociados
                    string checkQuery = "SELECT COUNT(*) FROM detalle_pedidos WHERE plato_id = " + id;
                    int tienePedidos = Convert.ToInt32(DatabaseHelper.ExecuteScalar(checkQuery));

                    if (tienePedidos > 0)
                    {
                        lblError.Text = "No se puede eliminar: este plato tiene pedidos asociados. Desactívalo en su lugar.";
                        lblError.Visible = true;
                        return;
                    }

                    string query = "DELETE FROM platos WHERE id = " + id;
                    DatabaseHelper.ExecuteNonQuery(query);
                    CargarMenu();
                }
            }
            catch (Exception ex)
            {
                lblError.Text = "Error: " + ex.Message;
                lblError.Visible = true;
            }
        }

        protected void ddlFiltroCategoria_SelectedIndexChanged(object sender, EventArgs e)
        {
            CargarMenu();
        }

        protected void btnCancelar_Click(object sender, EventArgs e)
        {
            LimpiarFormulario();
        }

        private void LimpiarFormulario()
        {
            hdnPlatoId.Value = "0";
            txtNombre.Text = "";
            txtDescripcion.Text = "";
            txtPrecio.Text = "";
            ddlCategoria.SelectedIndex = 0;
            chkDisponible.Checked = true;
            lblFormTitle.Text = "Agregar Nuevo Plato";
            btnCancelar.Visible = false;
            lblError.Visible = false;
        }
    }
}
