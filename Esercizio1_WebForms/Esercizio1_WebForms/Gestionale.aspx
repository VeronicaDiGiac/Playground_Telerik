<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Gestionale.aspx.cs" Inherits="Esercizio1_WebForms.Gestionale" %>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta http-equiv="Content-Type" content="text/html; charset=utf-8" />
    <title>Gestionale</title>
    <style>
        body { font-family: Segoe UI, Arial, sans-serif; }
        .barra { padding: 10px; background: #f4f8fb; border-radius: 6px; margin-bottom: 12px; }
        .sezione { margin-top: 30px; }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <%-- ============ INFRASTRUTTURA (1 di ciascuno per pagina) ============ --%>
        <telerik:RadScriptManager ID="RadScriptManager1" runat="server" />
        <%-- IL REGISTA: tutte le relazioni AJAX della pagina.
             NB: le AjaxSettings sono l'ULTIMO pezzo da attivare (vedi tip della traccia:
             "parti da una pagina che funziona in full postback, poi aggiungi l'AJAX"). --%>
        <telerik:RadAjaxManager ID="RadAjaxManager1" runat="server"
            OnAjaxRequest="RadAjaxManager1_AjaxRequest">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="DdlCategorie">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="GridProdotti" LoadingPanelID="LoadingPanel1" />
                        <telerik:AjaxUpdatedControl ControlID="LblMessaggio" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
                <telerik:AjaxSetting AjaxControlID="CmbCategorie">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="GridProdotti" LoadingPanelID="LoadingPanel1" />
                        <telerik:AjaxUpdatedControl ControlID="LblMessaggio" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
                <%-- Filtro date ordini: entrambi i picker aggiornano la griglia ordini --%>
                <telerik:AjaxSetting AjaxControlID="DpDataDa">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="GridOrdini" LoadingPanelID="LoadingPanel1" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
                <telerik:AjaxSetting AjaxControlID="DpDataA">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="GridOrdini" LoadingPanelID="LoadingPanel1" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
                <%-- Context menu (Elimina) --%>
                <telerik:AjaxSetting AjaxControlID="MenuProdotti">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="GridProdotti" LoadingPanelID="LoadingPanel1" />
                        <telerik:AjaxUpdatedControl ControlID="LblMessaggio" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
                <%-- Bottone "Modifica" dentro la GridTemplateColumn (ItemCommand):
                     GridProdotti deve comparire anche come INIZIATORE, non solo come
                     bersaglio, altrimenti quel click resta un postback pieno. --%>
                <telerik:AjaxSetting AjaxControlID="GridProdotti">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="GridProdotti" LoadingPanelID="LoadingPanel1" />
                        <telerik:AjaxUpdatedControl ControlID="LblMessaggio" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
                <%-- Rebind imperativo: iniziatore = il manager stesso.
                     Arriva da ajaxRequest("rebind") lanciato in onSchedaChiusa (pattern Es.8). --%>
                <telerik:AjaxSetting AjaxControlID="RadAjaxManager1">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="GridProdotti" LoadingPanelID="LoadingPanel1" />
                        <telerik:AjaxUpdatedControl ControlID="LblMessaggio" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadAjaxLoadingPanel ID="LoadingPanel1" runat="server" Skin="Default" />
        <%-- Gestore unico dei popup + dialoghi radconfirm/radalert.
             La finestra ospita SchedaProdotto.aspx (form insert/update). --%>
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
                // id della riga su cui si e' fatto clic destro
                var idSelezionato = null;
                // Clic destro su una riga: seleziona la riga e memorizza il suo id.
                function onRowContextMenu(sender, eventArgs) {
                    var menu = $find("<%= MenuProdotti.ClientID %>");
                    var row = eventArgs.get_gridDataItem();
                    row.set_selected(true);
                    idSelezionato = row.getDataKeyValue("IdProdotto");
                    menu.show(eventArgs.get_domEvent());
                }
                // MODIFICA -> apre la scheda in finestra modale (client-side, niente postback)
                function MenuProdotti_ItemClicked(sender, args) {
                    if (args.get_item().get_value() === "edit") {
                        radopen("SchedaProdotto.aspx?id=" + idSelezionato, "WndProdotto");
                    }
                }
                // NUOVO -> apre la scheda SENZA id: HfIdProdotto restera' vuoto => INSERT
                function apriNuovo() {
                    radopen("SchedaProdotto.aspx", "WndProdotto");
                    return false;   // niente postback del bottone
                }
                // ELIMINA -> conferma Telerik (asincrona) prima di procedere
                function MenuProdotti_ItemClicking(sender, args) {
                    var item = args.get_item();
                    if (item.get_value() !== "del") return;
                    if (item.get_attributes().getAttribute("confermato")) {
                        item.get_attributes().setAttribute("confermato", false);
                        return;
                    }
                    args.set_cancel(true);
                    radconfirm("Eliminare il prodotto?", function (ok) {
                        if (ok) {
                            item.get_attributes().setAttribute("confermato", true);
                            item.click();
                        }
                    });
                }
                // Chiusura scheda (pattern Es.8): rebind SOLO se la figlia ha salvato.
                function onSchedaChiusa(sender, args) {
                    if (args.get_argument() === "saved") {
                        $find("<%= RadAjaxManager1.ClientID %>").ajaxRequest("rebind");
                    }
                }
            </script>
        </telerik:RadCodeBlock>
        <h1>Gestionale prodotti &amp; ordini</h1>
        <asp:Label ID="LblMessaggio" runat="server" ForeColor="Red" Visible="false" />
        <%-- ============ SEZIONE PRODOTTI ============ --%>
        <div class="sezione">
            <h2>Prodotti</h2>
            <div class="barra">
                <telerik:RadDropDownList ID="DdlCategorie" runat="server" AutoPostBack="true"
                    DataTextField="Nome" DataValueField="IdCategoria" DefaultMessage="Seleziona…"
                    OnSelectedIndexChanged="Categoria_Changed" />
                <telerik:RadComboBox ID="CmbCategorie" runat="server" AutoPostBack="true"
                    DataTextField="Nome" DataValueField="IdCategoria" Filter="Contains"
                    EmptyMessage="Cerca categoria…" OnSelectedIndexChanged="Categoria_Changed" />
                <%-- ------------------------------------------------------------------
                     NOTA SULLA TRACCIA — filtro "Solo in evidenza" NON IMPLEMENTATO.
                     La prova finale chiede un asp:CheckBox "Solo in evidenza" che filtri
                     i prodotti col flag attivo, e una colonna Stato con pallino basato su
                     Eval("InEvidenza"). Ma la tabella Prodotti di PlaygroundSQL ha solo:
                         IdProdotto, Nome, IdCategoria, Prezzo, Giacenza
                     NON esiste alcuna colonna InEvidenza (ne' una colonna data).
                     La traccia non chiede di aggiungere colonne al DB, quindi il filtro
                     e' omesso e la GridTemplateColumn e' usata nella sua forma alternativa
                     prevista dalla traccia stessa: colonna "Azioni" con RadButton Modifica.
                     -> Da segnalare a Marco.
                ------------------------------------------------------------------ --%>
                <telerik:RadButton ID="BtnNuovo" runat="server" Text="Nuovo prodotto"
                    AutoPostBack="false" OnClientClicked="apriNuovo" />
            </div>
            <telerik:RadGrid ID="GridProdotti" runat="server"
                AutoGenerateColumns="False"
                AllowPaging="True"
                AllowSorting="True"
                OnNeedDataSource="GridProdotti_NeedDataSource"
                OnItemCommand="GridProdotti_ItemCommand">
                <MasterTableView DataKeyNames="IdProdotto" ClientDataKeyNames="IdProdotto">
                    <Columns>
                        <telerik:GridBoundColumn DataField="Nome" HeaderText="Prodotto" SortExpression="Nome" />
                        <telerik:GridBoundColumn DataField="Prezzo" HeaderText="Prezzo"
                            DataFormatString="{0:C}" SortExpression="Prezzo" />
                        <telerik:GridBoundColumn DataField="Categoria" HeaderText="Categoria" SortExpression="Categoria" />
                        <telerik:GridBoundColumn DataField="Giacenza" HeaderText="Giacenza" SortExpression="Giacenza" />
                        <%-- GridTemplateColumn: cella custom (forma "Azioni" prevista dalla traccia).
                             CommandArgument porta l'IdProdotto della riga tramite Eval.
                             ItemCommand della RadGrid (agganciato sopra) intercetta il click. --%>
                        <telerik:GridTemplateColumn HeaderText="Azioni">
                            <ItemTemplate>
                                <telerik:RadButton ID="BtnModifica" runat="server" Text="Modifica"
                                    CommandName="Modifica"
                                    CommandArgument='<%# Eval("IdProdotto") %>' />
                            </ItemTemplate>
                        </telerik:GridTemplateColumn>
                    </Columns>
                </MasterTableView>
                <ClientSettings EnableRowHoverStyle="true">
                    <Selecting AllowRowSelect="true" />
                    <ClientEvents OnRowContextMenu="onRowContextMenu" />
                </ClientSettings>
            </telerik:RadGrid>
            <telerik:RadContextMenu ID="MenuProdotti" runat="server"
                OnItemClick="MenuProdotti_ItemClick"
                OnClientItemClicked="MenuProdotti_ItemClicked"
                OnClientItemClicking="MenuProdotti_ItemClicking">
                <Items>
                    <telerik:RadMenuItem Text="Modifica" Value="edit" />
                    <telerik:RadMenuItem Text="Elimina" Value="del" />
                </Items>
            </telerik:RadContextMenu>
        </div>
        <%-- ============ SEZIONE ORDINI (master-detail) ============ --%>
        <div class="sezione">
            <h2>Ordini</h2>
            <div class="barra">
                Da:
                <telerik:RadDatePicker ID="DpDataDa" runat="server" AutoPostBack="true"
                    OnSelectedDateChanged="FiltroDate_Changed" />
                A:
                <telerik:RadDatePicker ID="DpDataA" runat="server" AutoPostBack="true"
                    OnSelectedDateChanged="FiltroDate_Changed" />
            </div>
            <telerik:RadGrid ID="GridOrdini" runat="server"
                AutoGenerateColumns="False"
                AllowPaging="True"
                AllowSorting="True"
                OnNeedDataSource="GridOrdini_NeedDataSource"
                OnDetailTableDataBind="GridOrdini_DetailTableDataBind">
                <MasterTableView DataKeyNames="IdOrdine" AutoGenerateColumns="False">
                    <DetailTables>
                        <telerik:GridTableView DataKeyNames="IdDettaglio" AutoGenerateColumns="False">
                            <ParentTableRelation>
                                <telerik:GridRelationFields MasterKeyField="IdOrdine" DetailKeyField="IdOrdine" />
                            </ParentTableRelation>
                            <Columns>
                                <telerik:GridBoundColumn DataField="Prodotto" HeaderText="Prodotto" />
                                <telerik:GridBoundColumn DataField="Quantita" HeaderText="Qta" />
                                <telerik:GridBoundColumn DataField="PrezzoUnitario" HeaderText="Prezzo"
                                    DataFormatString="{0:C2}" />
                            </Columns>
                        </telerik:GridTableView>
                    </DetailTables>
                    <Columns>
                        <telerik:GridBoundColumn DataField="IdOrdine" HeaderText="Ordine #" />
                        <telerik:GridBoundColumn DataField="DataOrdine" HeaderText="Data" DataFormatString="{0:d}" />
                        <telerik:GridBoundColumn DataField="Cliente" HeaderText="Cliente" />
                        <telerik:GridBoundColumn DataField="Stato" HeaderText="Stato" />
                    </Columns>
                </MasterTableView>
            </telerik:RadGrid>
        </div>
    </form>
</body>
</html>