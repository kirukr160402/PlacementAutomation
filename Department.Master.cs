using System;
using System.Web.UI;

namespace Placement_Automation
{
    public partial class DepartmentMaster : System.Web.UI.MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            try
            {
                // Check if user is logged in
                if (Session["UserId"] == null)
                {
                    Response.Redirect("Login.aspx");
                    return;
                }

                // Check if user is department coordinator (Role ID = 2)
                if (Session["UserRole"] != null && Convert.ToInt32(Session["UserRole"]) != 2)
                {
                    Response.Redirect("Unauthorized.aspx");
                    return;
                }

                if (!IsPostBack)
                {
                    // Set sidebar name and department - using correct control names from designer
                    if (Session["FullName"] != null)
                    {
                        lblDeptName.Text = Session["FullName"].ToString();
                    }

                    if (Session["CoordinatorDepartment"] != null)
                    {
                        lblDept.Text = Session["CoordinatorDepartment"].ToString();
                    }
                }
            }
            catch (Exception ex)
            {
                // Log the error
                System.Diagnostics.Debug.WriteLine("Error in Page_Load: " + ex.Message);
                throw;
            }
        }

        // Sidebar Navigation Methods
        protected void btnDashboard_Click(object sender, EventArgs e)
        {
            try
            {
                Response.Redirect("DepartmentDashboard.aspx");
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Error redirecting to Dashboard: " + ex.Message);
                // Show error on page
                Response.Write("<script>alert('Error: " + ex.Message + "');</script>");
            }
        }

        protected void btnAddStudent_Click(object sender, EventArgs e)
        {
            try
            {
                string dept = Session["CoordinatorDepartment"] != null ? Session["CoordinatorDepartment"].ToString() : "";
                string url = "AddStudent.aspx?Dept=" + Server.UrlEncode(dept);
                System.Diagnostics.Debug.WriteLine("Redirecting to: " + url);
                Response.Redirect(url);
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Error redirecting to AddStudent: " + ex.Message);
                Response.Write("<script>alert('Error: " + ex.Message + "');</script>");
            }
        }

        protected void btnEditStudent_Click(object sender, EventArgs e)
        {
            try
            {
                string dept = Session["CoordinatorDepartment"] != null ? Session["CoordinatorDepartment"].ToString() : "";

                // Redirect to Admin.aspx which has the student list with Edit buttons
                Response.Redirect("Admin.aspx?Dept=" + Server.UrlEncode(dept));
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Error redirecting to EditStudent: " + ex.Message);
                Response.Write("<script>alert('Error: " + ex.Message + "');</script>");
            }
        }

        protected void btnCheckStatus_Click(object sender, EventArgs e)
        {
            try
            {
                string dept = Session["CoordinatorDepartment"] != null ? Session["CoordinatorDepartment"].ToString() : "";
                // From DepartmentDashboard.aspx.cs, this appears to be CheckDriveStatus.aspx
                string url = "CheckStatus.aspx?Dept=" + Server.UrlEncode(dept);
                System.Diagnostics.Debug.WriteLine("Redirecting to: " + url);
                Response.Redirect(url);
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Error redirecting to CheckStatus: " + ex.Message);
                // Try alternative page names
                try
                {
                    string dept = Session["CoordinatorDepartment"] != null ? Session["CoordinatorDepartment"].ToString() : "";
                    Response.Redirect("CheckStatus.aspx?Dept=" + Server.UrlEncode(dept));
                }
                catch
                {
                    Response.Write("<script>alert('Check Status page not found. Please contact administrator.');</script>");
                }
            }
        }

        protected void btnUploadResume_Click(object sender, EventArgs e)
        {
            try
            {
                string dept = Session["CoordinatorDepartment"] != null ? Session["CoordinatorDepartment"].ToString() : "";
                // From DepartmentDashboard.aspx.cs, this should be UploadResume.aspx
                string url = "UploadResume.aspx?Dept=" + Server.UrlEncode(dept);
                System.Diagnostics.Debug.WriteLine("Redirecting to: " + url);
                Response.Redirect(url);
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Error redirecting to UploadResume: " + ex.Message);
                Response.Write("<script>alert('Upload Resume page not found. Please contact administrator.');</script>");
            }
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            try
            {
                Session.Clear();
                Session.Abandon();
                Response.Redirect("Login.aspx");
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Error during logout: " + ex.Message);
            }
        }

        protected void btnAddUser_Click(object sender, EventArgs e)
        {
            Response.Redirect("AddStudentUser.aspx");
        }
    }
}