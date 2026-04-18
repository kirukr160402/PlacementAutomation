using System;
using System.Web.UI;

namespace Placement_Automation
{
    public partial class Unauthorized : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                // Clear any existing sessions
                if (Session["UserID"] != null)
                {
                    // Log the unauthorized access attempt
                    System.Diagnostics.Debug.WriteLine("Unauthorized access attempt by User ID: " + Session["UserID"].ToString());
                }
            }
        }

        protected void btnLogin_Click(object sender, EventArgs e)
        {
            // Clear session and redirect to login page
            Session.Clear();
            Session.Abandon();
            Response.Redirect("Login.aspx");
        }
    }
}