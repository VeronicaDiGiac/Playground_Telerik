<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Prodotti.aspx.cs" Inherits="Esercizio1_WebForms.Prodotti" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta http-equiv="Content-Type" content="text/html; charset=utf-8" />
    <title></title>
    <style>
        h1 {
            text-align: center;
        }

        select {
            padding: 8px;
            margin-bottom: 16px;
            border-radius: 4px;
            border: 1px solid #ccc;
        }

        table {
            width: 100%;
            border-collapse: collapse;
        }

        table th, table td {
            padding: 10px;
            border: 1px solid #ccc;
            text-align: left;
        }

        table th {
            background-color: #f2f2f2;
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div>
            <h1>Prodotti</h1>
            <br />
            <div>
                <asp:DropDownList ID="DropDownCategorie" runat="server" AutoPostBack="true"
                    OnSelectedIndexChanged="SelectedIndexChanged" />
            </div>
            <div>
                <asp:GridView ID="GridViewProdotti" runat="server" />
            </div>
            <div>
                <asp:Label ID="LabelErrore" runat="server" ForeColor="Red" Visible="false" />
            </div>
        </div>
    </form>
</body>
</html>
