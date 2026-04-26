using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;

namespace LegacyRestaurante
{
    public partial class Pedidos : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                CargarPedidos();
                CargarPlatos();
            }
        }

        private void CargarPlatos()
        {
            try
            {
                // Solo platos disponibles
                string query = "SELECT id, nombre, precio FROM platos WHERE disponible = 1 ORDER BY categoria, nombre";
                DataTable dt = new DataTable();
                SqlDataReader reader = DatabaseHelper.ExecuteReader(query);
                dt.Load(reader);

                ddlPlatos.Items.Clear();
                foreach (DataRow row in dt.Rows)
                {
                    string text = row["nombre"].ToString() + " - $" + Convert.ToDecimal(row["precio"]).ToString("N2");
                    ddlPlatos.Items.Add(new ListItem(text, row["id"].ToString()));
                }
            }
            catch (Exception ex)
            {
                lblError.Text = "Error cargando platos: " + ex.Message;
                lblError.Visible = true;
            }
        }

        private void CargarPedidos()
        {
            try
            {
                // Pedidos más recientes primero
                string query = @"SELECT p.id, p.mesa, p.mesero, p.fecha, p.estado,
                    ISNULL((SELECT SUM(dp.cantidad * dp.precio_unitario) 
                            FROM detalle_pedidos dp WHERE dp.pedido_id = p.id), 0) as total
                    FROM pedidos p 
                    ORDER BY p.fecha DESC";

                DataTable dt = new DataTable();
                SqlDataReader reader = DatabaseHelper.ExecuteReader(query);
                dt.Load(reader);

                gvPedidos.DataSource = dt;
                gvPedidos.DataBind();
            }
            catch (Exception ex)
            {
                lblError.Text = "Error cargando pedidos: " + ex.Message;
                lblError.Visible = true;
            }
        }

        protected void btnCrearPedido_Click(object sender, EventArgs e)
        {
            try
            {
                lblError.Visible = false;
                lblSuccess.Visible = false;

                // Validaciones
                int mesa;
                if (!int.TryParse(txtMesa.Text, out mesa) || mesa <= 0 || mesa > 50)
                {
                    lblError.Text = "Número de mesa inválido (1-50)";
                    lblError.Visible = true;
                    return;
                }

                if (string.IsNullOrEmpty(txtMesero.Text.Trim()))
                {
                    lblError.Text = "El nombre del mesero es obligatorio";
                    lblError.Visible = true;
                    return;
                }

                // Verificar que no haya un pedido abierto en esa mesa
                string checkQuery = "SELECT COUNT(*) FROM pedidos WHERE mesa = " + mesa +
                    " AND estado NOT IN ('Entregado', 'Cerrado')";
                int pedidosAbiertos = Convert.ToInt32(DatabaseHelper.ExecuteScalar(checkQuery));

                if (pedidosAbiertos > 0)
                {
                    lblError.Text = "Ya hay un pedido abierto en la mesa " + mesa + ". Ciérralo primero.";
                    lblError.Visible = true;
                    return;
                }

                // Crear pedido
                string query = "INSERT INTO pedidos (mesa, mesero, fecha, estado) " +
                    "VALUES (" + mesa + ", '" + txtMesero.Text.Replace("'", "''") + "', GETDATE(), 'Abierto'); " +
                    "SELECT SCOPE_IDENTITY();";

                int pedidoId = Convert.ToInt32(DatabaseHelper.ExecuteScalar(query));

                // Mostrar panel de pedido activo
                lblPedidoId.Text = pedidoId.ToString();
                lblMesaActiva.Text = mesa.ToString();
                pnlPedidoActivo.Visible = true;
                CargarDetallePedido(pedidoId);
                CargarPedidos();

                lblSuccess.Text = "Pedido #" + pedidoId + " creado en mesa " + mesa;
                lblSuccess.Visible = true;

                txtMesa.Text = "";
                txtMesero.Text = "";
            }
            catch (Exception ex)
            {
                lblError.Text = "Error creando pedido: " + ex.Message;
                lblError.Visible = true;
            }
        }

        protected void btnAgregarPlato_Click(object sender, EventArgs e)
        {
            try
            {
                lblError.Visible = false;

                int pedidoId = Convert.ToInt32(lblPedidoId.Text);
                int platoId = Convert.ToInt32(ddlPlatos.SelectedValue);
                int cantidad;

                if (!int.TryParse(txtCantidad.Text, out cantidad) || cantidad <= 0 || cantidad > 20)
                {
                    lblError.Text = "Cantidad inválida (1-20)";
                    lblError.Visible = true;
                    return;
                }

                // Verificar que el pedido siga abierto
                string checkEstado = "SELECT estado FROM pedidos WHERE id = " + pedidoId;
                string estado = DatabaseHelper.ExecuteScalar(checkEstado).ToString();
                if (estado != "Abierto")
                {
                    lblError.Text = "Solo se pueden agregar platos a pedidos en estado 'Abierto'";
                    lblError.Visible = true;
                    return;
                }

                // Obtener precio actual del plato
                string precioQuery = "SELECT precio FROM platos WHERE id = " + platoId;
                decimal precio = Convert.ToDecimal(DatabaseHelper.ExecuteScalar(precioQuery));

                // Verificar si ya existe ese plato en el pedido
                string existeQuery = "SELECT id, cantidad FROM detalle_pedidos WHERE pedido_id = " + pedidoId + " AND plato_id = " + platoId;
                SqlDataReader reader = DatabaseHelper.ExecuteReader(existeQuery);

                if (reader.Read())
                {
                    // Ya existe: sumar cantidad
                    int detalleId = Convert.ToInt32(reader["id"]);
                    int cantidadExistente = Convert.ToInt32(reader["cantidad"]);
                    reader.Close();

                    string updateQuery = "UPDATE detalle_pedidos SET cantidad = " + (cantidadExistente + cantidad) +
                        " WHERE id = " + detalleId;
                    DatabaseHelper.ExecuteNonQuery(updateQuery);
                }
                else
                {
                    reader.Close();

                    // Insertar nuevo detalle
                    string notas = txtNotas.Text.Replace("'", "''");
                    string insertQuery = "INSERT INTO detalle_pedidos (pedido_id, plato_id, cantidad, precio_unitario, notas) " +
                        "VALUES (" + pedidoId + ", " + platoId + ", " + cantidad + ", " +
                        precio.ToString(System.Globalization.CultureInfo.InvariantCulture) + ", '" + notas + "')";
                    DatabaseHelper.ExecuteNonQuery(insertQuery);
                }

                txtCantidad.Text = "1";
                txtNotas.Text = "";
                CargarDetallePedido(pedidoId);
                CargarPedidos();
            }
            catch (Exception ex)
            {
                lblError.Text = "Error agregando plato: " + ex.Message;
                lblError.Visible = true;
            }
        }

        private void CargarDetallePedido(int pedidoId)
        {
            try
            {
                string query = @"SELECT dp.id, p.nombre as plato_nombre, dp.cantidad, 
                    dp.precio_unitario, (dp.cantidad * dp.precio_unitario) as subtotal, dp.notas
                    FROM detalle_pedidos dp 
                    INNER JOIN platos p ON dp.plato_id = p.id 
                    WHERE dp.pedido_id = " + pedidoId + " ORDER BY dp.id";

                DataTable dt = new DataTable();
                SqlDataReader reader = DatabaseHelper.ExecuteReader(query);
                dt.Load(reader);

                gvDetalle.DataSource = dt;
                gvDetalle.DataBind();

                // Calcular total
                string totalQuery = "SELECT ISNULL(SUM(cantidad * precio_unitario), 0) FROM detalle_pedidos WHERE pedido_id = " + pedidoId;
                decimal total = Convert.ToDecimal(DatabaseHelper.ExecuteScalar(totalQuery));
                lblTotal.Text = "Total: $" + total.ToString("N2");
            }
            catch (Exception ex)
            {
                lblError.Text = "Error cargando detalle: " + ex.Message;
                lblError.Visible = true;
            }
        }

        protected void gvDetalle_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "Quitar")
            {
                try
                {
                    int detalleId = Convert.ToInt32(e.CommandArgument);
                    string query = "DELETE FROM detalle_pedidos WHERE id = " + detalleId;
                    DatabaseHelper.ExecuteNonQuery(query);

                    int pedidoId = Convert.ToInt32(lblPedidoId.Text);
                    CargarDetallePedido(pedidoId);
                    CargarPedidos();
                }
                catch (Exception ex)
                {
                    lblError.Text = "Error quitando plato: " + ex.Message;
                    lblError.Visible = true;
                }
            }
        }

        protected void gvPedidos_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            int pedidoId = Convert.ToInt32(e.CommandArgument);

            try
            {
                if (e.CommandName == "VerDetalle")
                {
                    // Cargar detalle en el panel
                    string query = "SELECT mesa FROM pedidos WHERE id = " + pedidoId;
                    object mesa = DatabaseHelper.ExecuteScalar(query);

                    lblPedidoId.Text = pedidoId.ToString();
                    lblMesaActiva.Text = mesa.ToString();
                    pnlPedidoActivo.Visible = true;
                    CargarDetallePedido(pedidoId);
                }
                else if (e.CommandName == "AvanzarEstado")
                {
                    // Máquina de estados: Abierto → En Preparación → Listo → Entregado → Cerrado
                    string estadoQuery = "SELECT estado FROM pedidos WHERE id = " + pedidoId;
                    string estadoActual = DatabaseHelper.ExecuteScalar(estadoQuery).ToString();

                    string nuevoEstado = "";
                    switch (estadoActual)
                    {
                        case "Abierto":
                            // No avanzar si no tiene platos
                            string countQuery = "SELECT COUNT(*) FROM detalle_pedidos WHERE pedido_id = " + pedidoId;
                            int numPlatos = Convert.ToInt32(DatabaseHelper.ExecuteScalar(countQuery));
                            if (numPlatos == 0)
                            {
                                lblError.Text = "No se puede avanzar un pedido sin platos";
                                lblError.Visible = true;
                                return;
                            }
                            nuevoEstado = "En Preparación";
                            break;
                        case "En Preparación":
                            nuevoEstado = "Listo";
                            break;
                        case "Listo":
                            nuevoEstado = "Entregado";
                            break;
                        case "Entregado":
                            nuevoEstado = "Cerrado";
                            break;
                        default:
                            return; // Ya cerrado, no hacer nada
                    }

                    string updateQuery = "UPDATE pedidos SET estado = '" + nuevoEstado + "' WHERE id = " + pedidoId;
                    DatabaseHelper.ExecuteNonQuery(updateQuery);

                    lblSuccess.Text = "Pedido #" + pedidoId + " → " + nuevoEstado;
                    lblSuccess.Visible = true;

                    CargarPedidos();
                }
            }
            catch (Exception ex)
            {
                lblError.Text = "Error: " + ex.Message;
                lblError.Visible = true;
            }
        }

        protected void btnCerrarPanel_Click(object sender, EventArgs e)
        {
            pnlPedidoActivo.Visible = false;
        }
    }
}
