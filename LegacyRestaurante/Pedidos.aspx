<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Pedidos.aspx.cs" Inherits="LegacyRestaurante.Pedidos" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>El Buen Sazón - Pedidos</title>
    <style>
        body { font-family: Arial; margin: 20px; background-color: #f5f5f5; }
        h1 { color: #8B4513; }
        .grid { width: 100%; border-collapse: collapse; background: white; }
        .grid th { background-color: #8B4513; color: white; padding: 10px; text-align: left; }
        .grid td { padding: 8px; border-bottom: 1px solid #ddd; }
        .form-section { background: white; padding: 20px; margin: 20px 0; border: 1px solid #ddd; border-radius: 5px; }
        .btn { padding: 8px 16px; cursor: pointer; border: none; border-radius: 3px; margin: 2px; }
        .btn-primary { background-color: #8B4513; color: white; }
        .btn-warning { background-color: #ffc107; color: black; }
        .btn-info { background-color: #17a2b8; color: white; }
        .error { color: red; font-weight: bold; }
        .success { color: green; font-weight: bold; }
        .estado-abierto { color: #007bff; font-weight: bold; }
        .estado-preparacion { color: #ffc107; font-weight: bold; }
        .estado-listo { color: #28a745; font-weight: bold; }
        .estado-entregado { color: #17a2b8; font-weight: bold; }
        .estado-cerrado { color: #6c757d; font-weight: bold; }
        .pedido-detalle { margin: 10px 0; padding: 15px; background: #fff8f0; border: 1px solid #f0d9b5; }
        .total { font-size: 20px; font-weight: bold; color: #8B4513; }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <h1>🍽️ El Buen Sazón — Pedidos</h1>
        <a href="Menu.aspx">Ir a Menú</a> | <a href="Reportes.aspx">Ir a Reportes</a>
        <hr />

        <asp:Label ID="lblError" runat="server" CssClass="error" Visible="false"></asp:Label>
        <asp:Label ID="lblSuccess" runat="server" CssClass="success" Visible="false"></asp:Label>

        <!-- CREAR NUEVO PEDIDO -->
        <div class="form-section">
            <h3>Nuevo Pedido</h3>
            <label>Mesa #:</label>
            <asp:TextBox ID="txtMesa" runat="server" Width="60px"></asp:TextBox>
            <label>Mesero:</label>
            <asp:TextBox ID="txtMesero" runat="server" Width="200px"></asp:TextBox>
            <asp:Button ID="btnCrearPedido" runat="server" Text="Abrir Pedido" CssClass="btn btn-primary" OnClick="btnCrearPedido_Click" />
        </div>

        <!-- PEDIDO ACTIVO: AGREGAR PLATOS -->
        <asp:Panel ID="pnlPedidoActivo" runat="server" Visible="false">
            <div class="pedido-detalle">
                <h3>Pedido #<asp:Label ID="lblPedidoId" runat="server"></asp:Label> — Mesa <asp:Label ID="lblMesaActiva" runat="server"></asp:Label></h3>
                
                <label>Agregar plato:</label>
                <asp:DropDownList ID="ddlPlatos" runat="server"></asp:DropDownList>
                <label>Cantidad:</label>
                <asp:TextBox ID="txtCantidad" runat="server" Width="50px" Text="1"></asp:TextBox>
                <asp:TextBox ID="txtNotas" runat="server" Width="200px" placeholder="Notas (sin cebolla, etc.)"></asp:TextBox>
                <asp:Button ID="btnAgregarPlato" runat="server" Text="Agregar" CssClass="btn btn-primary" OnClick="btnAgregarPlato_Click" />

                <br /><br />
                <asp:GridView ID="gvDetalle" runat="server" CssClass="grid" AutoGenerateColumns="false"
                    OnRowCommand="gvDetalle_RowCommand">
                    <Columns>
                        <asp:BoundField DataField="plato_nombre" HeaderText="Plato" />
                        <asp:BoundField DataField="cantidad" HeaderText="Cant." />
                        <asp:BoundField DataField="precio_unitario" HeaderText="Precio Unit." DataFormatString="${0:N2}" />
                        <asp:BoundField DataField="subtotal" HeaderText="Subtotal" DataFormatString="${0:N2}" />
                        <asp:BoundField DataField="notas" HeaderText="Notas" />
                        <asp:TemplateField HeaderText="">
                            <ItemTemplate>
                                <asp:LinkButton ID="lnkQuitar" runat="server" CommandName="Quitar"
                                    CommandArgument='<%# Eval("id") %>' Text="❌ Quitar" />
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                </asp:GridView>

                <br />
                <asp:Label ID="lblTotal" runat="server" CssClass="total"></asp:Label>
                <br /><br />
                <asp:Button ID="btnCerrarPanel" runat="server" Text="Cerrar Panel" CssClass="btn" OnClick="btnCerrarPanel_Click" />
            </div>
        </asp:Panel>

        <hr />

        <!-- LISTA DE PEDIDOS -->
        <h3>Todos los Pedidos</h3>
        <asp:GridView ID="gvPedidos" runat="server" CssClass="grid" AutoGenerateColumns="false"
            OnRowCommand="gvPedidos_RowCommand" DataKeyNames="id">
            <Columns>
                <asp:BoundField DataField="id" HeaderText="# Pedido" />
                <asp:BoundField DataField="mesa" HeaderText="Mesa" />
                <asp:BoundField DataField="mesero" HeaderText="Mesero" />
                <asp:BoundField DataField="fecha" HeaderText="Fecha" DataFormatString="{0:dd/MM/yyyy HH:mm}" />
                <asp:BoundField DataField="total" HeaderText="Total" DataFormatString="${0:N2}" />
                <asp:TemplateField HeaderText="Estado">
                    <ItemTemplate>
                        <span class='<%# "estado-" + Eval("estado").ToString().ToLower().Replace(" ", "").Replace("preparación","preparacion") %>'>
                            <%# Eval("estado") %>
                        </span>
                    </ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Acciones">
                    <ItemTemplate>
                        <asp:LinkButton ID="lnkVer" runat="server" CommandName="VerDetalle"
                            CommandArgument='<%# Eval("id") %>' Text="👁️ Ver" />
                        <asp:LinkButton ID="lnkAvanzar" runat="server" CommandName="AvanzarEstado"
                            CommandArgument='<%# Eval("id") %>' Text="➡️ Avanzar Estado"
                            Visible='<%# Eval("estado").ToString() != "Cerrado" %>' />
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </form>
</body>
</html>
