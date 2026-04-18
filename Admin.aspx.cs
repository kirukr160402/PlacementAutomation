using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI.WebControls;
using System.Text;

namespace Placement_Automation
{
    public partial class Admin : System.Web.UI.Page
    {
        private string connectionString = ConfigurationManager.ConnectionStrings["PlacementConnectionString"].ConnectionString;
        private string userDepartment = string.Empty;
        private int userRole = 0;

        protected void Page_Load(object sender, EventArgs e)
        {
            // Check if user is logged in
            if (Session["UserID"] == null)
            {
                Response.Redirect("Login.aspx");
                return;
            }
            // After getting user role and department
            if (userRole == 1)
            {
                lblUserInfo.Text = "👑 Placement Coordinator - Viewing all students";
            }
            else if (userRole == 2)
            {
                lblUserInfo.Text = "🏛️ Department Coordinator - " + userDepartment + " department only";
            }
            // Get user role
            if (Session["UserRole"] != null)
            {
                userRole = Convert.ToInt32(Session["UserRole"]);
            }

            // Get department from session (for department coordinators)
            if (Session["CoordinatorDepartment"] != null)
            {
                userDepartment = Session["CoordinatorDepartment"].ToString();
            }

            // Check if user is authorized (Department Coordinator or Placement Coordinator)
            // Placement Coordinator (Role 1) can see all students
            // Department Coordinator (Role 2) can see only their department students
            if (userRole != 1 && userRole != 2)
            {
                Response.Redirect("Unauthorized.aspx");
                return;
            }

            if (!IsPostBack)
            {
                // Set department filter for Department Coordinators
                if (userRole == 2 && !string.IsNullOrEmpty(userDepartment))
                {
                    // For Department Coordinator, set the department dropdown to their department and disable it
                    if (ddlFilterDepartment.Items.FindByValue(userDepartment) != null)
                    {
                        ddlFilterDepartment.SelectedValue = userDepartment;
                        ddlFilterDepartment.Enabled = false;
                    }
                }

                LoadStudents();
            }
        }

        private void LoadStudents()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    StringBuilder query = new StringBuilder();
                    query.Append(@"
                        SELECT 
                            StudentID, 
                            Roll_No, 
                            FullName, 
                            Gender, 
                            Department, 
                            Year, 
                            CGPA, 
                            Email 
                        FROM tbl_Students 
                        WHERE 1=1");

                    // For Department Coordinator, only show students from their department
                    if (userRole == 2 && !string.IsNullOrEmpty(userDepartment))
                    {
                        query.Append(" AND Department = @UserDepartment");
                    }

                    // Add search filter
                    if (!string.IsNullOrEmpty(txtSearch.Text.Trim()))
                    {
                        query.Append(" AND (FullName LIKE @Search OR Roll_No LIKE @Search OR Register_No LIKE @Search)");
                    }

                    // Add gender filter
                    if (!string.IsNullOrEmpty(ddlFilterGender.SelectedValue))
                    {
                        query.Append(" AND Gender = @Gender");
                    }

                    // Add department filter (only if user is Placement Coordinator)
                    if (userRole == 1 && !string.IsNullOrEmpty(ddlFilterDepartment.SelectedValue))
                    {
                        query.Append(" AND Department = @Department");
                    }

                    // Add year filter
                    if (!string.IsNullOrEmpty(ddlFilterYear.SelectedValue))
                    {
                        query.Append(" AND Year = @Year");
                    }

                    query.Append(" ORDER BY FullName");

                    SqlCommand cmd = new SqlCommand(query.ToString(), conn);

                    // Add user department parameter for Department Coordinator
                    if (userRole == 2 && !string.IsNullOrEmpty(userDepartment))
                    {
                        cmd.Parameters.AddWithValue("@UserDepartment", userDepartment);
                    }

                    // Add search parameter
                    if (!string.IsNullOrEmpty(txtSearch.Text.Trim()))
                    {
                        cmd.Parameters.AddWithValue("@Search", "%" + txtSearch.Text.Trim() + "%");
                    }

                    // Add gender parameter
                    if (!string.IsNullOrEmpty(ddlFilterGender.SelectedValue))
                    {
                        cmd.Parameters.AddWithValue("@Gender", ddlFilterGender.SelectedValue);
                    }

                    // Add department parameter (only for Placement Coordinator)
                    if (userRole == 1 && !string.IsNullOrEmpty(ddlFilterDepartment.SelectedValue))
                    {
                        cmd.Parameters.AddWithValue("@Department", ddlFilterDepartment.SelectedValue);
                    }

                    // Add year parameter
                    if (!string.IsNullOrEmpty(ddlFilterYear.SelectedValue))
                    {
                        cmd.Parameters.AddWithValue("@Year", ddlFilterYear.SelectedValue);
                    }

                    SqlDataAdapter da = new SqlDataAdapter(cmd);
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    gvStudents.DataSource = dt;
                    gvStudents.DataBind();

                    // Display active filters
                    DisplayActiveFilters();
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading students: " + ex.Message, true);
            }
        }

        private void DisplayActiveFilters()
        {
            StringBuilder filters = new StringBuilder();
            bool hasFilters = false;

            // Show department filter for Placement Coordinator
            if (userRole == 1 && !string.IsNullOrEmpty(ddlFilterDepartment.SelectedValue))
            {
                filters.Append("<span class='active-filter-item'>🏛️ Dept: " + ddlFilterDepartment.SelectedValue + "</span> ");
                hasFilters = true;
            }

            // Show user's department for Department Coordinator
            if (userRole == 2 && !string.IsNullOrEmpty(userDepartment))
            {
                filters.Append("<span class='active-filter-item'>🏛️ Your Department: " + userDepartment + "</span> ");
                hasFilters = true;
            }

            if (!string.IsNullOrEmpty(txtSearch.Text.Trim()))
            {
                filters.Append("<span class='active-filter-item'>🔍 Search: " + txtSearch.Text.Trim() + "</span> ");
                hasFilters = true;
            }

            if (!string.IsNullOrEmpty(ddlFilterGender.SelectedValue))
            {
                filters.Append("<span class='active-filter-item'>👤 Gender: " + ddlFilterGender.SelectedValue + "</span> ");
                hasFilters = true;
            }

            if (!string.IsNullOrEmpty(ddlFilterYear.SelectedValue))
            {
                string yearText = ddlFilterYear.SelectedValue == "1" ? "1st Year" :
                                 (ddlFilterYear.SelectedValue == "2" ? "2nd Year" : "3rd Year");
                filters.Append("<span class='active-filter-item'>📅 " + yearText + "</span> ");
                hasFilters = true;
            }

            if (hasFilters)
            {
                lblActiveFilters.Text = filters.ToString();
                pnlActiveFilters.Visible = true;
            }
            else
            {
                pnlActiveFilters.Visible = false;
            }
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            gvStudents.PageIndex = 0;
            LoadStudents();
        }

        protected void btnResetFilters_Click(object sender, EventArgs e)
        {
            txtSearch.Text = "";
            ddlFilterGender.SelectedIndex = 0;

            // For Placement Coordinator, reset department dropdown
            if (userRole == 1)
            {
                ddlFilterDepartment.SelectedIndex = 0;
                ddlFilterDepartment.Enabled = true;
            }

            ddlFilterYear.SelectedIndex = 0;
            gvStudents.PageIndex = 0;
            LoadStudents();
        }

        protected void gvStudents_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvStudents.PageIndex = e.NewPageIndex;
            LoadStudents();
        }

        protected void gvStudents_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            int studentId = Convert.ToInt32(e.CommandArgument);

            if (e.CommandName == "EditRecord")
            {
                Response.Redirect("EditStudent.aspx?StudentID=" + studentId);
            }
            else if (e.CommandName == "ViewRecord")
            {
                Response.Redirect("ViewStudent.aspx?StudentID=" + studentId);
            }
            else if (e.CommandName == "DeleteRecord")
            {
                hfSelectedStudentID.Value = studentId.ToString();
                // Dialog is shown via JavaScript
            }
        }

        protected void btnConfirmDelete_Click(object sender, EventArgs e)
        {
            int studentId = Convert.ToInt32(hfSelectedStudentID.Value);
            DeleteStudent(studentId);
        }

        private void DeleteStudent(int studentId)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    // First check if student has any applications
                    string checkQuery = "SELECT COUNT(*) FROM tbl_DriveApplications WHERE StudentID = @StudentID";
                    SqlCommand checkCmd = new SqlCommand(checkQuery, conn);
                    checkCmd.Parameters.AddWithValue("@StudentID", studentId);
                    conn.Open();
                    int appCount = (int)checkCmd.ExecuteScalar();
                    conn.Close();

                    if (appCount > 0)
                    {
                        ShowMessage("Cannot delete this student. They have applied for drives.", true);
                        return;
                    }

                    // Delete the student
                    string deleteQuery = "DELETE FROM tbl_Students WHERE StudentID = @StudentID";
                    SqlCommand deleteCmd = new SqlCommand(deleteQuery, conn);
                    deleteCmd.Parameters.AddWithValue("@StudentID", studentId);
                    conn.Open();
                    int rowsAffected = deleteCmd.ExecuteNonQuery();
                    conn.Close();

                    if (rowsAffected > 0)
                    {
                        ShowMessage("Student deleted successfully!", false);
                        LoadStudents();
                    }
                    else
                    {
                        ShowMessage("Student not found.", true);
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error deleting student: " + ex.Message, true);
            }
        }

        private void ShowMessage(string message, bool isError)
        {
            lblMessage.Text = message;
            pnlMessage.Visible = true;
            pnlMessage.CssClass = isError ? "msg error" : "msg success";

            // Auto-hide message after 5 seconds
            string script = @"
                <script type='text/javascript'>
                    setTimeout(function() {
                        var msgPanel = document.getElementById('" + pnlMessage.ClientID + @"');
                        if(msgPanel) msgPanel.style.display = 'none';
                    }, 5000);
                </script>";
            ClientScript.RegisterStartupScript(this.GetType(), "HideMessage", script);
        }
    }
}