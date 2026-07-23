using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.Optimization;
using System.Web.UI;
using System.Web.UI.WebControls;
using Telerik.Web.UI;

namespace Esercizio1_WebForms
{
    public partial class OrdiniRad : System.Web.UI.Page
    {
        private string cs = ConfigurationManager.ConnectionStrings["PlaygroundSQL"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            // NB: qui non serve NIENTE per la griglia.
            //   La master si carica da sola via NeedDataSource (come in ProdottiRad),
        }

        // ----------------------------------------------------------------------
        // NEEDDATASOURCE — dati della griglia MASTER (gli Ordini)
        // ----------------------------------------------------------------------
        protected void GridOrdini_NeedDataSource(object sender, GridNeedDataSourceEventArgs e)
        {

            //GridOrdini.DataSource = new DataTable();
            
            // query + caricamento + assegnazione DataSource.

            string query = "SELECT Ordini.IdOrdine, Ordini.DataOrdine, Ordini.Stato, Clienti.Nome + ' ' + Clienti.Cognome AS Cliente FROM Ordini INNER JOIN Clienti ON Ordini.IdCliente = Clienti.IdCliente";
            try
            {
                using (var conn = new SqlConnection(cs))
                using (var cmd = new SqlCommand(query, conn))
                {
                    
                    conn.Open();
                    var tabella = new System.Data.DataTable();
                    tabella.Load(cmd.ExecuteReader());
                    GridOrdini.DataSource = tabella;
                    //return tabella;
                }
            }
            catch (Exception ex)
            {
                LabelErrore.Visible = true;
                LabelErrore.Text = ex.Message;
            }

        }

        // ----------------------------------------------------------------------
        // DETAILTABLEDATABIND — dati della griglia FIGLIA (righe dell'ordine)
        //   Scatta SOLO quando l'utente espande una riga (caricamento lazy).
        // ----------------------------------------------------------------------
        protected void GridOrdini_DetailTableDataBind(object sender, GridDetailTableDataBindEventArgs e)
        {
            // OBIETTIVO: caricare le righe di UN ordine, quello appena espanso.
            // TODO: lettura chiave padre + query parametrizzata + DataSource.

            int idOrdine = (int)e.DetailTableView.ParentItem.GetDataKeyValue("IdOrdine");

            string query = "SELECT DettagliOrdini.IdDettaglio, Prodotti.Nome AS Prodotto, DettagliOrdini.quantita, DettagliOrdini.PrezzoUnitario, DettagliOrdini.IdOrdine FROM DettagliOrdini INNER JOIN Prodotti ON DettagliOrdini.IdProdotto = Prodotti.IdProdotto";
            try
            {
                using (var conn = new SqlConnection(cs))
                using (var cmd = new SqlCommand(query, conn))
                {
                    //if (idCat != 0)
                    //{
                    cmd.Parameters.AddWithValue("@idOrdine", idOrdine);
                    //}
                    conn.Open();
                    var tabella = new System.Data.DataTable();
                    tabella.Load(cmd.ExecuteReader());
                    //return tabella;'
                    e.DetailTableView.DataSource = tabella;
                    
                }
            }
            catch (Exception ex)
            {
                LabelErrore.Visible = true;
                LabelErrore.Text = ex.Message;
            }

        }

    }
}