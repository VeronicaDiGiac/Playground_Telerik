using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Esercizio1_WebForms
{
    public partial class Prodotti : System.Web.UI.Page
    {
        private string cs = ConfigurationManager.ConnectionStrings["PlaygroundSQL"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        // Osservazione IsPostBack per ricordarlo: in Angular c'è la CD che è più
        // sofisticata, controlla di aggiornare in base ai cambiamenti dei dati stessi.
        // IsPostBack controlla se la pagina è stata ricaricata (es. un click) oppure
        // se è la prima volta che si apre, con un booleano.
        {
            if (!IsPostBack)        // solo al primo caricamento, non a ogni click
            {
                LoadCategories();   // qui dentro apri SqlConnection, esegui la query, leghi i dati
                LoadProducts();
            }
        }

        private void LoadCategories()
        {
            try
            {
                using (var conn = new SqlConnection(cs))
                using (var cmd = new SqlCommand("SELECT IdCategoria, Nome FROM Categorie", conn))
                {
                    conn.Open();
                    DropDownCategorie.DataSource = cmd.ExecuteReader();
                    DropDownCategorie.DataTextField = "Nome";
                    DropDownCategorie.DataValueField = "IdCategoria";
                    DropDownCategorie.DataBind();
                }
                DropDownCategorie.Items.Insert(0, new ListItem("Tutte le categorie", "0"));
            }
            catch (Exception ex)
            {
                LabelErrore.Visible = true;
                LabelErrore.Text = ex.Message;
            }
        }

        private void LoadProducts()
        {
            int idCategoria = int.Parse(DropDownCategorie.SelectedValue); 
            try
            {
                string query;
                if (idCategoria == 0)
                {
                    // nessun filtro
                    query = "SELECT Prodotti.Nome, Prodotti.Prezzo, Categorie.Nome AS Categoria FROM Prodotti INNER JOIN Categorie ON Prodotti.IdCategoria = Categorie.IdCategoria";
                }
                else
                {
                    query = "SELECT Prodotti.Nome, Prodotti.Prezzo, Categorie.Nome AS Categoria FROM Prodotti INNER JOIN Categorie ON Prodotti.IdCategoria = Categorie.IdCategoria WHERE Prodotti.IdCategoria = @idCat";
                }

                using (var conn = new SqlConnection(cs))
                using (var cmd = new SqlCommand(query, conn))
                {
                    if (idCategoria != 0)
                    {
                        cmd.Parameters.AddWithValue("@idCat", idCategoria);
                    }
                    conn.Open();
                    GridViewProdotti.DataSource = cmd.ExecuteReader();
                    GridViewProdotti.DataBind();
                }
            }
            catch (Exception ex)
            {
                LabelErrore.Visible = true;
                LabelErrore.Text = ex.Message;
            }
        }

        protected void SelectedIndexChanged(object sender, EventArgs e)
        {
            LoadProducts();
        }
    }
}