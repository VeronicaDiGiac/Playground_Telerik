using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using Telerik.Web.UI;

namespace Esercizio1_WebForms
{
    public partial class SchedaProdotto : System.Web.UI.Page
    {
        private string cs = ConfigurationManager.ConnectionStrings["PlaygroundSQL"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                // 1. Popola la tendina categorie (serve sempre, nuovo o modifica)
                try
                {
                    using (var conn = new SqlConnection(cs))
                    using (var cmd = new SqlCommand("SELECT IdCategoria, Nome FROM Categorie", conn))
                    {
                        conn.Open();
                        var tabella = new DataTable();
                        tabella.Load(cmd.ExecuteReader());
                        DdlCategoriaForm.DataSource = tabella;
                        DdlCategoriaForm.DataTextField = "Nome";
                        DdlCategoriaForm.DataValueField = "IdCategoria";
                        DdlCategoriaForm.DataBind();
                    }
                }
                catch (Exception ex)
                {
                    LabelErrore.Visible = true;
                    LabelErrore.Text = ex.Message;
                    return;
                }

                //  Leggi l'id dalla query string: tre casi distinti
                string idString = Request.QueryString["id"];

                // vuoto
                if (string.IsNullOrEmpty(idString))
                {
                    return;
                }

                // presente ma non numerico: quello si' e' un errore.
                int id;
                if (!int.TryParse(idString, out id))
                {
                    LabelErrore.Visible = true;
                    LabelErrore.Text = "Id prodotto non valido.";
                    return;
                }

                //  presente e valido
                string query = "SELECT Nome, Prezzo, Giacenza, IdCategoria FROM Prodotti WHERE IdProdotto = @id";
                try
                {
                    using (var conn = new SqlConnection(cs))
                    using (var cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@id", id);
                        conn.Open();
                        using (var reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                TxtNome.Text = reader["Nome"].ToString();
                                NumPrezzo.Value = Convert.ToDouble(reader["Prezzo"]);
                                NumGiacenza.Value = Convert.ToDouble(reader["Giacenza"]);
                                DdlCategoriaForm.SelectedValue = reader["IdCategoria"].ToString();
                                HfIdProdotto.Value = id.ToString();
                            }
                            else
                            {
                                LabelErrore.Visible = true;
                                LabelErrore.Text = "Prodotto non trovato.";
                            }
                        }
                    }
                }
                catch (Exception ex)
                {
                    LabelErrore.Visible = true;
                    LabelErrore.Text = ex.Message;
                }
            }
        }

        protected void BtnSalva_Click(object sender, EventArgs e)
        {
            LabelErrore.Visible = false;

            //  Leggi i valori dai controlli
            string nome = TxtNome.Text;
            double? prezzo = NumPrezzo.Value;
            double? giacenza = NumGiacenza.Value;
            int idCategoria = int.Parse(DdlCategoriaForm.SelectedValue);

            //  Validazione
            if (string.IsNullOrWhiteSpace(nome) || prezzo == null || prezzo < 0 || giacenza == null)
            {
                LabelErrore.Visible = true;
                LabelErrore.Text = "Nome, prezzo e giacenza sono obbligatori; il prezzo non puo' essere negativo.";
                return;
            }

            //  HfIdProdotto vuoto => nuovo prodotto (INSERT).
            bool isNuovo = string.IsNullOrEmpty(HfIdProdotto.Value);

            string query;
            if (isNuovo)
            {
                query = "INSERT INTO Prodotti (Nome, Prezzo, IdCategoria, Giacenza) " +
                        "VALUES (@nome, @prezzo, @idCat, @giacenza)";
            }
            else
            {
                query = "UPDATE Prodotti SET Nome=@nome, Prezzo=@prezzo, IdCategoria=@idCat, Giacenza=@giacenza " +
                        "WHERE IdProdotto=@id";
            }

            try
            {
                using (var conn = new SqlConnection(cs))
                using (var cmd = new SqlCommand(query, conn))
                {
                    cmd.Parameters.AddWithValue("@nome", nome);
                    cmd.Parameters.AddWithValue("@prezzo", prezzo.Value);
                    cmd.Parameters.AddWithValue("@idCat", idCategoria);
                    cmd.Parameters.AddWithValue("@giacenza", (int)giacenza.Value);

                    if (!isNuovo)
                    {
                        int id = int.Parse(HfIdProdotto.Value);
                        cmd.Parameters.AddWithValue("@id", id);
                    }

                    conn.Open();
                    cmd.ExecuteNonQuery();
                    ScriptManager.RegisterStartupScript(this, GetType(), "chiudi", "chiudiScheda();", true);
                }
            }
            catch (Exception ex)
            {
                LabelErrore.Visible = true;
                LabelErrore.Text = ex.Message;
                return;
            }
        }
    }
}