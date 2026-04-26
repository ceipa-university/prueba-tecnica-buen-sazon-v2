using System;
using System.Data;
using System.Data.SqlClient;

namespace LegacyRestaurante
{
    public partial class Reportes : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                // Fechas por defecto: último mes
                txtFechaDesde.Text = DateTime.Now.AddDays(-30).ToString("yyyy-MM-dd");
                txtFechaHasta.Text = DateTime.Now.ToString("yyyy-MM-dd");
            }
        }

        protected void btnConsultar_Click(object sender, EventArgs e)
        {
            try
            {
                lblError.Visible = false;

                DateTime fechaDesde, fechaHasta;
                if (!DateTime.TryParse(txtFechaDesde.Text, out fechaDesde) ||
                    !DateTime.TryParse(txtFechaHasta.Text, out fechaHasta))
                {
                    lblError.Text = "Fechas inválidas";
                    lblError.Visible = true;
                    return;
                }

                if (fechaDesde > fechaHasta)
                {
                    lblError.Text = "La fecha 'desde' no puede ser mayor que 'hasta'";
                    lblError.Visible = true;
                    return;
                }

                // ==============================
                // RESUMEN GENERAL
                // ==============================
                // Solo pedidos cerrados o entregados cuentan como venta
                string resumenQuery = @"
                    SELECT 
                        COUNT(DISTINCT p.id) as total_pedidos,
                        ISNULL(SUM(dp.cantidad * dp.precio_unitario), 0) as total_ventas
                    FROM pedidos p
                    INNER JOIN detalle_pedidos dp ON p.id = dp.pedido_id
                    WHERE p.estado IN ('Entregado', 'Cerrado')
                    AND p.fecha >= '" + fechaDesde.ToString("yyyy-MM-dd") + "' " +
                    "AND p.fecha < '" + fechaHasta.AddDays(1).ToString("yyyy-MM-dd") + "'";

                SqlDataReader resumenReader = DatabaseHelper.ExecuteReader(resumenQuery);
                if (resumenReader.Read())
                {
                    int totalPedidos = Convert.ToInt32(resumenReader["total_pedidos"]);
                    decimal totalVentas = Convert.ToDecimal(resumenReader["total_ventas"]);
                    decimal promedio = totalPedidos > 0 ? totalVentas / totalPedidos : 0;

                    lblTotalVentas.Text = "$" + totalVentas.ToString("N2");
                    lblTotalPedidos.Text = totalPedidos.ToString();
                    lblPromedioTicket.Text = "$" + promedio.ToString("N2");
                }
                resumenReader.Close();

                // ==============================
                // PLATO ESTRELLA (más vendido)
                // ==============================
                string estrellaQuery = @"
                    SELECT TOP 1 pl.nombre, pl.categoria, SUM(dp.cantidad) as total_vendido,
                        SUM(dp.cantidad * dp.precio_unitario) as total_facturado
                    FROM detalle_pedidos dp
                    INNER JOIN platos pl ON dp.plato_id = pl.id
                    INNER JOIN pedidos p ON dp.pedido_id = p.id
                    WHERE p.estado IN ('Entregado', 'Cerrado')
                    AND p.fecha >= '" + fechaDesde.ToString("yyyy-MM-dd") + "' " +
                    "AND p.fecha < '" + fechaHasta.AddDays(1).ToString("yyyy-MM-dd") + "' " +
                    @"GROUP BY pl.nombre, pl.categoria
                    ORDER BY total_vendido DESC";

                SqlDataReader estrellaReader = DatabaseHelper.ExecuteReader(estrellaQuery);
                if (estrellaReader.Read())
                {
                    lblPlatoEstrella.Text = estrellaReader["nombre"].ToString() +
                        " (" + estrellaReader["categoria"].ToString() + ") — " +
                        estrellaReader["total_vendido"].ToString() + " unidades vendidas — $" +
                        Convert.ToDecimal(estrellaReader["total_facturado"]).ToString("N2");
                }
                else
                {
                    lblPlatoEstrella.Text = "No hay ventas en este período";
                }
                estrellaReader.Close();

                // ==============================
                // VENTAS POR CATEGORÍA
                // ==============================
                string categoriasQuery = @"
                    SELECT pl.categoria, 
                        SUM(dp.cantidad) as cantidad_vendida,
                        SUM(dp.cantidad * dp.precio_unitario) as total_ventas,
                        CAST(SUM(dp.cantidad * dp.precio_unitario) * 100.0 / 
                            NULLIF((SELECT SUM(dp2.cantidad * dp2.precio_unitario) 
                                    FROM detalle_pedidos dp2 
                                    INNER JOIN pedidos p2 ON dp2.pedido_id = p2.id 
                                    WHERE p2.estado IN ('Entregado', 'Cerrado')
                                    AND p2.fecha >= '" + fechaDesde.ToString("yyyy-MM-dd") + "' " +
                                    "AND p2.fecha < '" + fechaHasta.AddDays(1).ToString("yyyy-MM-dd") + "'), 0) AS DECIMAL(5,1)) as porcentaje " +
                    @"FROM detalle_pedidos dp
                    INNER JOIN platos pl ON dp.plato_id = pl.id
                    INNER JOIN pedidos p ON dp.pedido_id = p.id
                    WHERE p.estado IN ('Entregado', 'Cerrado')
                    AND p.fecha >= '" + fechaDesde.ToString("yyyy-MM-dd") + "' " +
                    "AND p.fecha < '" + fechaHasta.AddDays(1).ToString("yyyy-MM-dd") + "' " +
                    "GROUP BY pl.categoria ORDER BY total_ventas DESC";

                DataTable dtCategorias = new DataTable();
                SqlDataReader catReader = DatabaseHelper.ExecuteReader(categoriasQuery);
                dtCategorias.Load(catReader);
                gvCategorias.DataSource = dtCategorias;
                gvCategorias.DataBind();

                // ==============================
                // DETALLE POR PLATO
                // ==============================
                string detalleQuery = @"
                    SELECT pl.nombre, pl.categoria, 
                        SUM(dp.cantidad) as cantidad_vendida,
                        SUM(dp.cantidad * dp.precio_unitario) as total_ventas
                    FROM detalle_pedidos dp
                    INNER JOIN platos pl ON dp.plato_id = pl.id
                    INNER JOIN pedidos p ON dp.pedido_id = p.id
                    WHERE p.estado IN ('Entregado', 'Cerrado')
                    AND p.fecha >= '" + fechaDesde.ToString("yyyy-MM-dd") + "' " +
                    "AND p.fecha < '" + fechaHasta.AddDays(1).ToString("yyyy-MM-dd") + "' " +
                    "GROUP BY pl.nombre, pl.categoria ORDER BY total_ventas DESC";

                DataTable dtDetalle = new DataTable();
                SqlDataReader detReader = DatabaseHelper.ExecuteReader(detalleQuery);
                dtDetalle.Load(detReader);
                gvDetallePlatos.DataSource = dtDetalle;
                gvDetallePlatos.DataBind();

                pnlResultados.Visible = true;
            }
            catch (Exception ex)
            {
                lblError.Text = "Error generando reporte: " + ex.Message;
                lblError.Visible = true;
            }
        }
    }
}
