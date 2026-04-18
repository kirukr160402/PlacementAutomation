using System;
using System.Web.UI;

namespace Placement_Automation
{
    public partial class Student : System.Web.UI.MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                if (Session["UserName"] != null)
                {
                    lblStudentName.Text = Session["UserName"].ToString();
                }
            }
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();
            Response.Redirect("Login.aspx");
        }

        protected void btnDashboard_Click(object sender, EventArgs e)
        {
            Response.Redirect("StudentDashboard.aspx");
        }

        protected void btnViewDetails_Click(object sender, EventArgs e)
        {
            Response.Redirect("ViewStudentDetails.aspx");
        }

        protected void btnApplicationStatus_Click(object sender, EventArgs e)
        {
            Response.Redirect("StudentApplicationStatus.aspx");
        }
    }
}