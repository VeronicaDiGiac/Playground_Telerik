<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="OrdiniRad.aspx.cs" Inherits="Esercizio1_WebForms.OrdiniRad" %>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta http-equiv="Content-Type" content="text/html; charset=utf-8" />
    <title>Ordini (master-detail)</title>
    <style>
        .badge {
            display: inline-block;
            padding: 4px 8px;
            border-radius: 4px;
            font-size: 12px;
            font-weight: bold;
            color: white;
            text-align: center;
        }

        .badge.in_corso {
            background-color: #ffc107;   
            color: #212529;             
        }

        .badge.consegnato {
            background-color: #28a745;  
        }

        .badge.spedito {
            background-color: #17a2b8;   
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
    
        <telerik:RadScriptManager ID="RadScriptManager1" runat="server" />

        <h1>Ordini</h1>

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
                            <telerik:GridBoundColumn DataField="PrezzoUnitario" HeaderText="Prezzo" DataFormatString="{0:C2}" />
                        </Columns>
                    </telerik:GridTableView>
                </DetailTables>

                <Columns>
                    <telerik:GridBoundColumn DataField="IdOrdine" HeaderText="Ordine #" />
                    <telerik:GridBoundColumn DataField="DataOrdine" HeaderText="Data" DataFormatString="{0:d}" />
                    <telerik:GridBoundColumn DataField="Cliente" HeaderText="Cliente" />
                    <telerik:GridTemplateColumn HeaderText="Stato" SortExpression="Stato">
                        <ItemTemplate>
                            <span class='<%# "badge " + Eval("Stato") %>'><%# Eval("Stato") %></span>
                        </ItemTemplate>
                    </telerik:GridTemplateColumn>
                </Columns>
            </MasterTableView>
        </telerik:RadGrid>

        <asp:HiddenField ID="HiddenFieldIdOrdine" runat="server" Value="0" />

        <div>
            <asp:Label ID="LabelErrore" runat="server" ForeColor="Red" Visible="false" />
        </div>

    </form>
</body>
</html>