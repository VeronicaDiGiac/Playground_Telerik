<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="ProdottiRad.aspx.cs" Inherits="Esercizio1_WebForms.ProdottiRad" %>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta http-equiv="Content-Type" content="text/html; charset=utf-8" />
    <title>Prodotti</title>
    <style>
    </style>
</head>
<body>
    <form id="form1" runat="server">

        <telerik:RadScriptManager ID="RadScriptManager1" runat="server" />

        <telerik:RadAjaxManager ID="RadAjaxManager1" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="DdlCategorie">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="RadGridProdotti" LoadingPanelID="LoadingPanel1" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
                <telerik:AjaxSetting AjaxControlID="CmbCategorie">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="RadGridProdotti" LoadingPanelID="LoadingPanel1" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>

        <telerik:RadAjaxLoadingPanel ID="LoadingPanel1" runat="server" Skin="Default" />

        <%-- Un solo RadWindowManager per pagina: gestisce la finestra modale
             della scheda prodotto e fornisce i dialoghi radconfirm/radalert. --%>
        <telerik:RadWindowManager ID="WindowManager1" runat="server"
            Modal="true" VisibleStatusbar="false" Behaviors="Close,Move">
            <Windows>
                <telerik:RadWindow ID="WndProdotto" runat="server"
                    Title="Scheda prodotto" Width="520" Height="420"
                    OnClientClose="onSchedaChiusa" />
            </Windows>
        </telerik:RadWindowManager>

        <telerik:RadCodeBlock ID="CodeBlock1" runat="server">
            <script type="text/javascript">
                var idSelezionato = null;

                function onRowContextMenu(sender, eventArgs) {
                    var menu = $find("<%= MenuProdotti.ClientID %>");
                    var row = eventArgs.get_gridDataItem();
                    row.set_selected(true);
                    idSelezionato = row.getDataKeyValue("IdProdotto");
                    menu.show(eventArgs.get_domEvent());
                }

                // Scelta di una voce del menu (client-side)
                function MenuProdotti_ItemClicking(sender, args) {
                    var val = args.get_item().get_value();

                    if (val === "edit") {
                        // Apri la scheda del prodotto selezionato in finestra modale.
                        args.set_cancel(true);   
                        radopen("SchedaProdotto.aspx?id=" + idSelezionato, "WndProdotto");
                    }
                    else if (val === "del") {
                        if (!args.get_item().get_attributes().getAttribute("confermato")) {
                            args.set_cancel(true);
                            var item = args.get_item();
                            radconfirm("Eliminare il prodotto?", function (ok) {
                                if (ok) {
                                    item.get_attributes().setAttribute("confermato", true);
                                    item.click();   
                                }
                            });
                        }
                        else {
                            args.get_item().get_attributes().setAttribute("confermato", false);
                        }
                    }
                }

                // Chiusura della scheda: ricarica la griglia della pagina madre.
                function onSchedaChiusa(sender, args) {
                    var grid = $find("<%= RadGridProdotti.ClientID %>");
                    grid.get_masterTableView().rebind();
                }
            </script>
        </telerik:RadCodeBlock>

        <div style="margin-top: 30px;">
            <h1>Prodotti (RadGrid Telerik)</h1>

            <div style="padding: 10px;">
                <telerik:RadDropDownList ID="DdlCategorie" runat="server" AutoPostBack="true"
                    DataTextField="Nome" DataValueField="IdCategoria" DefaultMessage="Seleziona…"
                    OnSelectedIndexChanged="Categoria_Changed" />
                <telerik:RadComboBox ID="CmbCategorie" runat="server" AutoPostBack="true"
                    DataTextField="Nome" DataValueField="IdCategoria" Filter="Contains"
                    EmptyMessage="Cerca categoria…" OnSelectedIndexChanged="Categoria_Changed" />
            </div>

            <telerik:RadGrid ID="RadGridProdotti" runat="server"
                AutoGenerateColumns="False"
                AllowPaging="True"
                AllowSorting="True"
                OnNeedDataSource="RadGridProdotti_NeedDataSource">
                <MasterTableView DataKeyNames="IdProdotto" ClientDataKeyNames="IdProdotto">
                    <Columns>
                        <telerik:GridBoundColumn DataField="Nome" HeaderText="Prodotto" />
                        <telerik:GridBoundColumn DataField="Prezzo" HeaderText="Prezzo" DataFormatString="{0:C}" />
                        <telerik:GridBoundColumn DataField="Categoria" HeaderText="Categoria" />
                    </Columns>
                </MasterTableView>
                <ClientSettings EnableRowHoverStyle="true">
                    <Selecting AllowRowSelect="true" />
                    <ClientEvents OnRowContextMenu="onRowContextMenu" />
                </ClientSettings>
            </telerik:RadGrid>

            <div>
                <asp:Label ID="LabelErrore" runat="server" ForeColor="Red" Visible="false" />
            </div>
        </div>

        <h1>Form Aggiungi prodotto</h1>
        <telerik:RadDropDownList ID="DdlCategoriaForm" runat="server"
            DataTextField="Nome" DataValueField="IdCategoria" DefaultMessage="Scegli categoria…" />
        <telerik:RadTextBox ID="TxtNome" runat="server" EmptyMessage="Nome prodotto" />
        <telerik:RadNumericTextBox ID="NumPrezzo" runat="server" Type="Currency" MinValue="0" EmptyMessage="Prezzo" />
        <telerik:RadNumericTextBox ID="NumGiacenza" runat="server" Type="Number" MinValue="0" NumberFormat-DecimalDigits="0" EmptyMessage="Giacenza" />
        <telerik:RadDatePicker ID="DpData" runat="server" EmptyMessage="gg/mm/aaaa" />
        <asp:CheckBox ID="ChkEvidenza" runat="server" Text="In evidenza" />
        <asp:HiddenField ID="HfIdProdotto" runat="server" />
        <telerik:RadButton ID="BtnSalva" runat="server" Text="Salva" OnClick="BtnSalva_Click" />

        <telerik:RadContextMenu ID="MenuProdotti" runat="server"
            OnItemClick="MenuProdotti_ItemClick"
            OnClientItemClicking="MenuProdotti_ItemClicking">
            <Items>
                <telerik:RadMenuItem Text="Modifica" Value="edit" />
                <telerik:RadMenuItem Text="Elimina" Value="del" />
            </Items>
        </telerik:RadContextMenu>

    </form>
</body>
</html>
