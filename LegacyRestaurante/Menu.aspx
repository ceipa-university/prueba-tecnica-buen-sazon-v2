<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Menu.aspx.cs" Inherits="LegacyRestaurante.Menu" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>El Buen Sazón - Gestión del Menú</title>
    <style>
        body { font-family: Arial; margin: 20px; background-color: #f5f5f5; }
        h1 { color: #8B4513; }
        .grid { width: 100%; border-collapse: collapse; background: white; }
        .grid th { background-color: #8B4513; color: white; padding: 10px; text-align: left; }
        .grid td { padding: 8px; border-bottom: 1px solid #ddd; }
        .grid tr:hover { background-color: #fff3e0; }
        .form-section { background: white; padding: 20px; margin: 20px 0; border: 1px solid #ddd; border-radius: 5px; }
        .form-section label { display: inline-block; width: 120px; font-weight: bold; }
        .form-section input, .form-section select, .form-section textarea { margin: 5px 0; padding: 5px; }
        .btn { padding: 8px 16px; cursor: pointer; border: none; border-radius: 3px; margin: 2px; }
        .btn-primary { background-color: #8B4513; color: white; }
        .btn-danger { background-color: #dc3545; color: white; }
        .btn-success { background-color: #28a745; color: white; }
        .error { color: red; font-weight: bold; }
        .filtro { margin: 10px 0; padding: 10px; background: #fff8f0; border: 1px solid #f0d9b5; }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <h1>🍽️ El Buen Sazón — Gestión del Menú</h1>
        <a href="Pedidos.aspx">Ir a Pedidos</a> | <a href="Reportes.aspx">Ir a Reportes</a>
        <hr />

        <asp:Label ID="lblError" runat="server" CssClass="error" Visible="false"></asp:Label>

        <!-- FORMULARIO CREAR / EDITAR -->
        <div class="form-section">
            <h3><asp:Label ID="lblFormTitle" runat="server" Text="Agregar Nuevo Plato"></asp:Label></h3>
            <asp:HiddenField ID="hdnPlatoId" runat="server" Value="0" />
            
            <div>
                <label>Nombre:</label>
                <asp:TextBox ID="txtNombre" runat="server" MaxLength="100" Width="300px"></asp:TextBox>
            </div>
            <div>
                <label>Descripción:</label>
                <asp:TextBox ID="txtDescripcion" runat="server" TextMode="MultiLine" Rows="2" Width="300px"></asp:TextBox>
            </div>
            <div>
                <label>Precio:</label>
                <asp:TextBox ID="txtPrecio" runat="server" Width="100px"></asp:TextBox>
            </div>
            <div>
                <label>Categoría:</label>
                <asp:DropDownList ID="ddlCategoria" runat="server">
                    <asp:ListItem Value="Entradas">Entradas</asp:ListItem>
                    <asp:ListItem Value="Platos Fuertes">Platos Fuertes</asp:ListItem>
                    <asp:ListItem Value="Sopas">Sopas</asp:ListItem>
                    <asp:ListItem Value="Bebidas">Bebidas</asp:ListItem>
                    <asp:ListItem Value="Postres">Postres</asp:ListItem>
                </asp:DropDownList>
            </div>
            <div>
                <label>Disponible:</label>
                <asp:CheckBox ID="chkDisponible" runat="server" Checked="true" />
            </div>
            <br />
            <asp:Button ID="btnGuardar" runat="server" Text="Guardar" CssClass="btn btn-primary" OnClick="btnGuardar_Click" />
            <asp:Button ID="btnCancelar" runat="server" Text="Cancelar" CssClass="btn" OnClick="btnCancelar_Click" Visible="false" />
        </div>

        <!-- FILTRO -->
        <div class="filtro">
            <label>Filtrar por categoría:</label>
            <asp:DropDownList ID="ddlFiltroCategoria" runat="server" AutoPostBack="true" OnSelectedIndexChanged="ddlFiltroCategoria_SelectedIndexChanged">
                <asp:ListItem Value="">-- Todas --</asp:ListItem>
                <asp:ListItem Value="Entradas">Entradas</asp:ListItem>
                <asp:ListItem Value="Platos Fuertes">Platos Fuertes</asp:ListItem>
                <asp:ListItem Value="Sopas">Sopas</asp:ListItem>
                <asp:ListItem Value="Bebidas">Bebidas</asp:ListItem>
                <asp:ListItem Value="Postres">Postres</asp:ListItem>
            </asp:DropDownList>
        </div>

        <!-- GRILLA -->
        <asp:GridView ID="gvMenu" runat="server" CssClass="grid" AutoGenerateColumns="false"
            OnRowCommand="gvMenu_RowCommand" DataKeyNames="id">
            <Columns>
                <asp:BoundField DataField="id" HeaderText="ID" />
                <asp:BoundField DataField="nombre" HeaderText="Nombre" />
                <asp:BoundField DataField="descripcion" HeaderText="Descripción" />
                <asp:BoundField DataField="precio" HeaderText="Precio" DataFormatString="${0:N2}" />
                <asp:BoundField DataField="categoria" HeaderText="Categoría" />
                <asp:TemplateField HeaderText="Disponible">
                    <ItemTemplate>
                        <%# Convert.ToBoolean(Eval("disponible")) ? "✅ Sí" : "❌ No" %>
                    </ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Acciones">
                    <ItemTemplate>
                        <asp:LinkButton ID="lnkEditar" runat="server" CommandName="Editar" CommandArgument='<%# Eval("id") %>' Text="✏️ Editar" />
                        <asp:LinkButton ID="lnkToggle" runat="server" CommandName="Toggle" CommandArgument='<%# Eval("id") %>'
                            Text='<%# Convert.ToBoolean(Eval("disponible")) ? "🚫 Desactivar" : "✅ Activar" %>' />
                        <asp:LinkButton ID="lnkEliminar" runat="server" CommandName="Eliminar" CommandArgument='<%# Eval("id") %>'
                            Text="🗑️ Eliminar" OnClientClick="return confirm('¿Seguro que quieres eliminar este plato?');" />
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </form>
</body>
</html>
