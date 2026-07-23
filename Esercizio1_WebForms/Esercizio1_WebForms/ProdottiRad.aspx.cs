using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;
using Telerik.Web.UI;

namespace Esercizio1_WebForms
{
    public partial class ProdottiRad : System.Web.UI.Page
    {
        private string cs = ConfigurationManager.ConnectionStrings["PlaygroundSQL"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                CaricaCategorie();
            }
        }

        // Popola i tre selettori di categoria dallo stesso DataTable.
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

                    DdlCategoriaForm.DataSource = tabella;
                    DdlCategoriaForm.DataTextField = "Nome";
                    DdlCategoriaForm.DataValueField = "IdCategoria";
                    DdlCategoriaForm.DataBind();
                }

                DdlCategorie.Items.Insert(0, new DropDownListItem("Tutte le categorie", "0"));
                CmbCategorie.Items.Insert(0, new RadComboBoxItem("Tutte le categorie", "0"));
            }
            catch (Exception ex)
            {
                LabelErrore.Visible = true;
                LabelErrore.Text = ex.Message;
            }
        }

        // Cambio categoria: sincronizza i due selettori-filtro e ricarica la griglia.
        protected void Categoria_Changed(object sender, EventArgs e)
        {
            if (sender == DdlCategorie)
                CmbCategorie.SelectedValue = DdlCategorie.SelectedValue;
            if (sender == CmbCategorie)
                DdlCategorie.SelectedValue = CmbCategorie.SelectedValue;

            RadGridProdotti.Rebind();
        }

        // Query prodotti filtrata per categoria (0 = tutte).
        private DataTable FiltraProdotti(int idCat)
        {
            string query = "SELECT Prodotti.IdProdotto, Prodotti.Nome, Prodotti.Prezzo, Categorie.Nome AS Categoria " +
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
                LabelErrore.Visible = true;
                LabelErrore.Text = ex.Message;
            }
            return new DataTable();
        }

        // La griglia viene qui a prendere i dati (primo load e ogni Rebind).
        protected void RadGridProdotti_NeedDataSource(object sender, GridNeedDataSourceEventArgs e)
        {
            int idCategoria;
            if (!int.TryParse(DdlCategorie.SelectedValue, out idCategoria))
                idCategoria = 0;

            RadGridProdotti.DataSource = FiltraProdotti(idCategoria);
        }

        // ===== ESERCIZIO 4 — Salvataggio nuovo prodotto =====
        protected void BtnSalva_Click(object sender, EventArgs e)
        {
            LabelErrore.Visible = false;

            string nome = TxtNome.Text;
            double? prezzo = NumPrezzo.Value;
            double? giacenza = NumGiacenza.Value;
            DateTime? data = DpData.SelectedDate;
            bool inEvidenza = ChkEvidenza.Checked;
            int idCategoria = int.Parse(DdlCategoriaForm.SelectedValue);

            if (string.IsNullOrWhiteSpace(nome) || prezzo == null || prezzo < 0 || giacenza == null)
            {
                LabelErrore.Visible = true;
                LabelErrore.Text = "Nome, prezzo e giacenza sono obbligatori; il prezzo non puo' essere negativo.";
                return;
            }

            if (data == null)
                data = DateTime.Today;

            string query = "INSERT INTO Prodotti (Nome, Prezzo, IdCategoria, Giacenza) " +
                           "VALUES (@nome, @prezzo, @idCat, @giacenza)";
            try
            {
                using (var conn = new SqlConnection(cs))
                using (var cmd = new SqlCommand(query, conn))
                {
                    cmd.Parameters.AddWithValue("@nome", nome);
                    cmd.Parameters.AddWithValue("@prezzo", prezzo.Value);
                    cmd.Parameters.AddWithValue("@idCat", idCategoria);
                    cmd.Parameters.AddWithValue("@giacenza", giacenza.Value);
                    conn.Open();
                    cmd.ExecuteNonQuery();
                }
            }
            catch (Exception ex)
            {
                LabelErrore.Visible = true;
                LabelErrore.Text = ex.Message;
                return;
            }

            TxtNome.Text = "";
            NumPrezzo.Value = null;
            NumGiacenza.Value = null;
            DpData.Clear();
            ChkEvidenza.Checked = false;
            HfIdProdotto.Value = "";

            RadGridProdotti.Rebind();
        }

        // ===== ESERCIZIO 6 — Context menu (Modifica / Elimina) =====
        protected void MenuProdotti_ItemClick(object sender, RadMenuEventArgs e)
        {
            LabelErrore.Visible = false;

            // Riga cliccata = riga selezionata dal JS (set_selected al clic destro)
            GridDataItem riga = RadGridProdotti.SelectedItems.Count > 0
                ? (GridDataItem)RadGridProdotti.SelectedItems[0]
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
                    LabelErrore.Visible = true;
                    LabelErrore.Text = ex.Message;
                    return;
                }
            }
            //else if (e.Item.Value == "edit")
            //{
            //    // Passo 3b — precompilare il form (da fare dopo)
            //}

            RadGridProdotti.Rebind();
        }
    
    protected void RadAjaxManager1_AjaxRequest(object sender, AjaxRequestEventArgs e)
        {
            if ( e.Argument == "rebind"){
                RadGridProdotti.Rebind();
            }
        }
    }
    
}