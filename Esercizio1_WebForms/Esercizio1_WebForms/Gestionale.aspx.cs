using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;
using Telerik.Web.UI;

namespace Esercizio1_WebForms
{
    public partial class Gestionale : System.Web.UI.Page
    {
        private string cs = ConfigurationManager.ConnectionStrings["PlaygroundSQL"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                CaricaCategorie();
            }
        }

        // ====================================================================
        // PRODOTTI
        // ====================================================================

        private void CaricaCategorie()
        {
            try
            {
                using (var conn = new SqlConnection(cs))
                using (var cmd = new SqlCommand("SELECT IdCategoria, Nome FROM Categorie", conn))
                {
                    conn.Open();
                    var tabella = new DataTable();
                    tabella.Load(cmd.ExecuteReader());

                    DdlCategorie.DataSource = tabella;
                    DdlCategorie.DataTextField = "Nome";
                    DdlCategorie.DataValueField = "IdCategoria";
                    DdlCategorie.DataBind();

                    CmbCategorie.DataSource = tabella;
                    CmbCategorie.DataTextField = "Nome";
                    CmbCategorie.DataValueField = "IdCategoria";
                    CmbCategorie.DataBind();
                }

                DdlCategorie.Items.Insert(0, new DropDownListItem("Tutte le categorie", "0"));
                CmbCategorie.Items.Insert(0, new RadComboBoxItem("Tutte le categorie", "0"));
            }
            catch (Exception ex)
            {
                LblMessaggio.Visible = true;
                LblMessaggio.Text = ex.Message;
            }
        }

        protected void Categoria_Changed(object sender, EventArgs e)
        {
            if (sender == DdlCategorie)
                CmbCategorie.SelectedValue = DdlCategorie.SelectedValue;
            if (sender == CmbCategorie)
                DdlCategorie.SelectedValue = CmbCategorie.SelectedValue;

            GridProdotti.Rebind();
        }

        // Query prodotti filtrata (0 = tutte). Giacenza aggiunta all'elenco campi.
        private DataTable FiltraProdotti(int idCat)
        {
            string query = "SELECT Prodotti.IdProdotto, Prodotti.Nome, Prodotti.Prezzo, Prodotti.Giacenza, Categorie.Nome AS Categoria " +
                           "FROM Prodotti " +
                           "INNER JOIN Categorie ON Prodotti.IdCategoria = Categorie.IdCategoria " +
                           "WHERE (@idCat = 0 OR Prodotti.IdCategoria = @idCat)";
            try
            {
                using (var conn = new SqlConnection(cs))
                using (var cmd = new SqlCommand(query, conn))
                {
                    cmd.Parameters.AddWithValue("@idCat", idCat);
                    conn.Open();
                    var tabella = new DataTable();
                    tabella.Load(cmd.ExecuteReader());
                    return tabella;
                }
            }
            catch (Exception ex)
            {
                LblMessaggio.Visible = true;
                LblMessaggio.Text = ex.Message;
            }
            return new DataTable();
        }

        protected void GridProdotti_NeedDataSource(object sender, GridNeedDataSourceEventArgs e)
        {
            int idCategoria;
            if (!int.TryParse(DdlCategorie.SelectedValue, out idCategoria))
                idCategoria = 0;

            GridProdotti.DataSource = FiltraProdotti(idCategoria);
        }

        // Bottone "Modifica" nella GridTemplateColumn: CommandName="Modifica",
        // CommandArgument = IdProdotto (bindato con Eval nel markup).
        // Siamo lato server, quindi per aprire la finestra registriamo uno
        // script che chiama radopen, esattamente come fa gia' apriNuovo() lato client.
        protected void GridProdotti_ItemCommand(object sender, GridCommandEventArgs e)
        {
            if (e.CommandName != "Modifica")
                return;

            int id = Convert.ToInt32(e.CommandArgument);
            string script = string.Format(
                "radopen('SchedaProdotto.aspx?id={0}', 'WndProdotto');", id);
            ScriptManager.RegisterStartupScript(this, GetType(), "apriModifica_" + id, script, true);
        }

        protected void MenuProdotti_ItemClick(object sender, RadMenuEventArgs e)
        {
            LblMessaggio.Visible = false;

            GridDataItem riga = GridProdotti.SelectedItems.Count > 0
                ? (GridDataItem)GridProdotti.SelectedItems[0]
                : null;

            if (riga == null)
                return;

            int id = (int)riga.GetDataKeyValue("IdProdotto");

            if (e.Item.Value == "del")
            {
                string query = "DELETE FROM Prodotti WHERE IdProdotto = @id";
                try
                {
                    using (var conn = new SqlConnection(cs))
                    using (var cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@id", id);
                        conn.Open();
                        cmd.ExecuteNonQuery();
                    }
                }
                catch (Exception ex)
                {
                    LblMessaggio.Visible = true;
                    LblMessaggio.Text = ex.Message;
                    return;
                }

                LblMessaggio.Visible = true;
                LblMessaggio.Text = "Prodotto eliminato.";
            }

            GridProdotti.Rebind();
        }

        // ====================================================================
        // ORDINI (master-detail)
        // ====================================================================

        protected void GridOrdini_NeedDataSource(object sender, GridNeedDataSourceEventArgs e)
        {
            DateTime? da = DpDataDa.SelectedDate;
            DateTime? a = DpDataA.SelectedDate;

            string query = "SELECT Ordini.IdOrdine, Ordini.DataOrdine, Ordini.Stato, " +
                           "Clienti.Nome + ' ' + Clienti.Cognome AS Cliente " +
                           "FROM Ordini " +
                           "INNER JOIN Clienti ON Ordini.IdCliente = Clienti.IdCliente " +
                           "WHERE (@da IS NULL OR Ordini.DataOrdine >= @da) AND (@a IS NULL OR Ordini.DataOrdine <= @a)";
            try
            {
                using (var conn = new SqlConnection(cs))
                using (var cmd = new SqlCommand(query, conn))
                {
                    cmd.Parameters.AddWithValue("@da", da.HasValue ? (object)da.Value : DBNull.Value);
                    cmd.Parameters.AddWithValue("@a", a.HasValue ? (object)a.Value : DBNull.Value);

                    conn.Open();
                    var tabella = new DataTable();
                    tabella.Load(cmd.ExecuteReader());
                    GridOrdini.DataSource = tabella;
                }
            }
            catch (Exception ex)
            {
                LblMessaggio.Visible = true;
                LblMessaggio.Text = ex.Message;
            }
        }

        protected void GridOrdini_DetailTableDataBind(object sender, GridDetailTableDataBindEventArgs e)
        {
            string query = "SELECT DettagliOrdini.IdDettaglio, Prodotti.Nome AS Prodotto, " +
                           "DettagliOrdini.Quantita, DettagliOrdini.PrezzoUnitario, DettagliOrdini.IdOrdine " +
                           "FROM DettagliOrdini " +
                           "INNER JOIN Prodotti ON DettagliOrdini.IdProdotto = Prodotti.IdProdotto";
            try
            {
                using (var conn = new SqlConnection(cs))
                using (var cmd = new SqlCommand(query, conn))
                {
                    conn.Open();
                    var tabella = new DataTable();
                    tabella.Load(cmd.ExecuteReader());
                    e.DetailTableView.DataSource = tabella;
                }
            }
            catch (Exception ex)
            {
                LblMessaggio.Visible = true;
                LblMessaggio.Text = ex.Message;
            }
        }

        protected void FiltroDate_Changed(object sender, Telerik.Web.UI.Calendar.SelectedDateChangedEventArgs e)
        {
            GridOrdini.Rebind();
        }

        // ====================================================================
        // AJAX — rebind imperativo dal popup (pattern Es.8)
        // ====================================================================

        protected void RadAjaxManager1_AjaxRequest(object sender, AjaxRequestEventArgs e)
        {
            if (e.Argument == "rebind")
            {
                GridProdotti.Rebind();
                LblMessaggio.Visible = true;
                LblMessaggio.Text = "Prodotto salvato.";
            }
        }
    }
}