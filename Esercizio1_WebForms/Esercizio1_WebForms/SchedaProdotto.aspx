<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="SchedaProdotto.aspx.cs" Inherits="Esercizio1_WebForms.SchedaProdotto" %>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta http-equiv="Content-Type" content="text/html; charset=utf-8" />
    <title>Scheda prodotto</title>
</head>
<body>
    <form id="form1" runat="server">

        <telerik:RadScriptManager ID="RadScriptManager1" runat="server" />
        <script>
            function GetRadWindow() {
                var w = null;
                if (window.radWindow) w = window.radWindow;
                else if (window.frameElement && window.frameElement.radWindow) w = window.frameElement.radWindow;
                return w;
            }
            function chiudiScheda() {
                var w = GetRadWindow();
                if (w) w.Close("saved");
            }
        </script>

        <div style="padding: 20px;">
            <h2>Scheda prodotto</h2>

            <telerik:RadDropDownList ID="DdlCategoriaForm" runat="server"
                DataTextField="Nome" DataValueField="IdCategoria" DefaultMessage="Scegli categoria…" />
            <telerik:RadTextBox ID="TxtNome" runat="server" EmptyMessage="Nome prodotto" />
            <telerik:RadNumericTextBox ID="NumPrezzo" runat="server" Type="Currency" MinValue="0" EmptyMessage="Prezzo" />
            <telerik:RadNumericTextBox ID="NumGiacenza" runat="server" Type="Number" MinValue="0" NumberFormat-DecimalDigits="0" EmptyMessage="Giacenza" />
            <telerik:RadDatePicker ID="DpData" runat="server" EmptyMessage="gg/mm/aaaa" />
            <asp:CheckBox ID="ChkEvidenza" runat="server" Text="In evidenza" />

            <%-- L'id del prodotto in modifica: lo leggi dalla query string in Page_Load
                 e lo tieni qui, cosi' al salvataggio sai quale record aggiornare. --%>
            <asp:HiddenField ID="HfIdProdotto" runat="server" />

            <telerik:RadButton ID="BtnSalva" runat="server" Text="Salva" OnClick="BtnSalva_Click" />

            <div>
                <asp:Label ID="LabelErrore" runat="server" ForeColor="Red" Visible="false" />
            </div>
        </div>

    </form>
</body>
</html>
