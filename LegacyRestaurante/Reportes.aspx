<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Reportes.aspx.cs" Inherits="LegacyRestaurante.Reportes" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>El Buen Sazón - Reportes de Ventas</title>
    <style>
        body { font-family: Arial; margin: 20px; background-color: #f5f5f5; }
        h1 { color: #8B4513; }
        h3 { color: #A0522D; }
        .grid { width: 100%; border-collapse: collapse; background: white; margin: 10px 0; }
        .grid th { background-color: #8B4513; color: white; padding: 10px; text-align: left; }
        .grid td { padding: 8px; border-bottom: 1px solid #ddd; }
        .form-section { background: white; padding: 20px; margin: 20px 0; border: 1px solid #ddd; border-radius: 5px; }
        .btn { padding: 8px 16px; cursor: pointer; border: none; border-radius: 3px; margin: 2px; }
        .btn-primary { background-color: #8B4513; color: white; }
        .error { color: red; font-weight: bold; }
        .resumen { background: #fff8f0; padding: 20px; border: 2px solid #f0d9b5; border-radius: 5px; margin: 15px 0; }
        .stat { font-size: 24px; font-weight: bold; color: #8B4513; }
        .stat-label { font-size: 14px; color: #666; }
        .stats-container { display: flex; gap: 30px; flex-wrap: wrap; }
        .stat-box { text-align: center; min-width: 150px; }
        .plato-estrella { background: #fff3cd; padding: 15px; border-radius: 5px; border: 1px solid #ffc107; margin: 10px 0; }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <h1>📊 El Buen Sazón — Reportes de Ventas</h1>
        <a href="Menu.aspx">Ir a Menú</a> | <a href="Pedidos.aspx">Ir a Pedidos</a>
        <hr />

        <asp:Label ID="lblError" runat="server" CssClass="error" Visible="false"></asp:Label>

        <!-- FILTRO DE FECHAS -->
        <div class="form-section">
            <h3>Rango de Fechas</h3>
            <label>Desde:</label>
            <asp:TextBox ID="txtFechaDesde" runat="server" TextMode="Date"></asp:TextBox>
            <label>Hasta:</label>
            <asp:TextBox ID="txtFechaHasta" runat="server" TextMode="Date"></asp:TextBox>
            <asp:Button ID="btnConsultar" runat="server" Text="Consultar" CssClass="btn btn-primary" OnClick="btnConsultar_Click" />
        </div>

        <!-- RESULTADOS -->
        <asp:Panel ID="pnlResultados" runat="server" Visible="false">

            <!-- RESUMEN GENERAL -->
            <div class="resumen">
                <h3>Resumen General</h3>
                <div class="stats-container">
                    <div class="stat-box">
                        <div class="stat"><asp:Label ID="lblTotalVentas" runat="server"></asp:Label></div>
                        <div class="stat-label">Total Ventas</div>
                    </div>
                    <div class="stat-box">
                        <div class="stat"><asp:Label ID="lblTotalPedidos" runat="server"></asp:Label></div>
                        <div class="stat-label">Pedidos</div>
                    </div>
                    <div class="stat-box">
                        <div class="stat"><asp:Label ID="lblPromedioTicket" runat="server"></asp:Label></div>
                        <div class="stat-label">Ticket Promedio</div>
                    </div>
                </div>
            </div>

            <!-- PLATO ESTRELLA -->
            <div class="plato-estrella">
                <h3>⭐ Plato Estrella del Período</h3>
                <asp:Label ID="lblPlatoEstrella" runat="server" Font-Size="18px"></asp:Label>
            </div>

            <!-- VENTAS POR CATEGORÍA -->
            <h3>Ventas por Categoría</h3>
            <asp:GridView ID="gvCategorias" runat="server" CssClass="grid" AutoGenerateColumns="false">
                <Columns>
                    <asp:BoundField DataField="categoria" HeaderText="Categoría" />
                    <asp:BoundField DataField="cantidad_vendida" HeaderText="Unidades Vendidas" />
                    <asp:BoundField DataField="total_ventas" HeaderText="Total Ventas" DataFormatString="${0:N2}" />
                    <asp:BoundField DataField="porcentaje" HeaderText="% del Total" DataFormatString="{0:N1}%" />
                </Columns>
            </asp:GridView>

            <!-- DETALLE POR PLATO -->
            <h3>Detalle por Plato</h3>
            <asp:GridView ID="gvDetallePlatos" runat="server" CssClass="grid" AutoGenerateColumns="false">
                <Columns>
                    <asp:BoundField DataField="nombre" HeaderText="Plato" />
                    <asp:BoundField DataField="categoria" HeaderText="Categoría" />
                    <asp:BoundField DataField="cantidad_vendida" HeaderText="Unidades" />
                    <asp:BoundField DataField="total_ventas" HeaderText="Total" DataFormatString="${0:N2}" />
                </Columns>
            </asp:GridView>

        </asp:Panel>
    </form>
</body>
</html>
