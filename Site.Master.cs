using System;
using System.Web.UI;

namespace Placement_Automation
{
    public partial class Site : System.Web.UI.MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // Check if user is logged in
            if (Session["UserId"] == null)
            {
                Response.Redirect("Login.aspx");
                return;
            }

            if (!IsPostBack)
            {
                // Set sidebar name
                if (Session["FullName"] != null)
                {
                    lblSidebarName.Text = Session["FullName"].ToString();
                }
            }
        }

        // Sidebar Navigation Methods
        protected void btnTraining_Click(object sender, EventArgs e)
        {
            Response.Redirect("AddTraining.aspx");
        }

        protected void btnAddDrive_Click(object sender, EventArgs e)
        {
            Response.Redirect("AddDrive.aspx");
        }

        protected void btnManageOffers_Click(object sender, EventArgs e)
        {
            Response.Redirect("AddOffer.aspx");
        }

        protected void btnAddCompany_Click(object sender, EventArgs e)
        {
            Response.Redirect("AddCompany.aspx");
        }

        protected void btnReports_Click(object sender, EventArgs e)
        {
            Response.Redirect("Reports.aspx");
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();
            Response.Redirect("Login.aspx");
        }

        protected void btnSidebarAddUser_Click(object sender, EventArgs e)
        {
            Response.Redirect("AddUser.aspx");
        }
    }
}