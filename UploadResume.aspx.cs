using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.IO;
using System.Web.UI.WebControls;

namespace Placement_Automation
{
    public partial class UploadResume : System.Web.UI.Page
    {
        string conStr = ConfigurationManager.ConnectionStrings["PlacementConnectionString"].ConnectionString;
        private string userDepartment = string.Empty;

        protected void Page_Load(object sender, EventArgs e)
        {
            // Check if user is logged in
            if (Session["UserId"] == null || Session["CoordinatorDepartment"] == null)
            {
                Response.Redirect("Login.aspx");
                return;
            }

            // Check if user is Department Coordinator (Role ID = 2)
            if (Session["UserRole"] != null && Convert.ToInt32(Session["UserRole"]) != 2)
            {
                Response.Redirect("Unauthorized.aspx");
                return;
            }

            userDepartment = Session["CoordinatorDepartment"].ToString();

            if (!IsPostBack)
            {
                LoadStudents();
            }
        }

        // Fixed: Removed default parameter value
        private void LoadStudents()
        {
            LoadStudentsWithSearch("");
        }

        // Added this method to handle search
        private void LoadStudentsWithSearch(string searchText)
        {
            try
            {
                DataTable dt = new DataTable();
                using (SqlConnection con = new SqlConnection(conStr))
                {
                    string query = @"
                        SELECT 
                            StudentID, 
                            Register_No, 
                            Roll_No, 
                            FullName, 
                            Year, 
                            Course,
                            ISNULL(Resume, '') as ResumePath
                        FROM tbl_Students 
                        WHERE Department = @Department";

                    if (!string.IsNullOrEmpty(searchText))
                    {
                        query += @" AND (FullName LIKE '%' + @Search + '%' 
                                   OR Register_No LIKE '%' + @Search + '%'
                                   OR Roll_No LIKE '%' + @Search + '%')";
                    }

                    query += " ORDER BY FullName";

                    SqlDataAdapter da = new SqlDataAdapter(query, con);
                    da.SelectCommand.Parameters.AddWithValue("@Department", userDepartment);

                    if (!string.IsNullOrEmpty(searchText))
                    {
                        da.SelectCommand.Parameters.AddWithValue("@Search", searchText);
                    }

                    da.Fill(dt);
                }

                gvStudents.DataSource = dt;
                gvStudents.DataBind();

                // Show statistics
                int totalStudents = dt.Rows.Count;
                int studentsWithResume = 0;
                foreach (DataRow row in dt.Rows)
                {
                    if (row["ResumePath"] != null && !string.IsNullOrEmpty(row["ResumePath"].ToString()))
                    {
                        studentsWithResume++;
                    }
                }

                if (totalStudents > 0)
                {
                    // Fixed: Removed string interpolation
                    lblStats.Text = "📊 Total: " + totalStudents + " students | 📄 With Resume: " + studentsWithResume + " | ⏳ Pending: " + (totalStudents - studentsWithResume);
                    pnlStats.Visible = true;
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading students: " + ex.Message, "error");
                System.Diagnostics.Debug.WriteLine("Error in LoadStudents: " + ex.Message);
            }
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            gvStudents.PageIndex = 0;
            LoadStudentsWithSearch(txtSearch.Text.Trim());
        }

        protected void btnClear_Click(object sender, EventArgs e)
        {
            txtSearch.Text = "";
            gvStudents.PageIndex = 0;
            LoadStudents();
        }

        protected void gvStudents_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvStudents.PageIndex = e.NewPageIndex;
            LoadStudentsWithSearch(txtSearch.Text.Trim());
        }

        protected void btnUpload_Click(object sender, EventArgs e)
        {
            Button btn = (Button)sender;
            int studentId = Convert.ToInt32(btn.CommandArgument);

            // Find the FileUpload control in the same row
            GridViewRow row = (GridViewRow)btn.NamingContainer;
            FileUpload fuResume = (FileUpload)row.FindControl("fuResume");

            if (fuResume != null && fuResume.HasFile)
            {
                UploadResumeForStudent(studentId, fuResume, row);
            }
            else
            {
                ShowMessage("Please select a file to upload.", "error");
            }
        }

        private void UploadResumeForStudent(int studentId, FileUpload fuResume, GridViewRow row)
        {
            try
            {
                // Validate file type (PDF only)
                if (Path.GetExtension(fuResume.FileName).ToLower() != ".pdf")
                {
                    ShowMessage("Only PDF files are allowed.", "error");
                    return;
                }

                // Validate file size (max 5MB)
                if (fuResume.PostedFile.ContentLength > 5 * 1024 * 1024)
                {
                    ShowMessage("File size must be less than 5MB.", "error");
                    return;
                }

                // Get student details for filename
                string rollNo = "";
                using (SqlConnection con = new SqlConnection(conStr))
                {
                    string query = "SELECT Roll_No FROM tbl_Students WHERE StudentID = @StudentID";
                    SqlCommand cmd = new SqlCommand(query, con);
                    cmd.Parameters.AddWithValue("@StudentID", studentId);
                    con.Open();
                    object result = cmd.ExecuteScalar();
                    if (result != null)
                    {
                        rollNo = result.ToString();
                    }
                    con.Close();
                }

                if (string.IsNullOrEmpty(rollNo))
                {
                    ShowMessage("Could not find student roll number.", "error");
                    return;
                }

                // Create folder if it doesn't exist
                string folderPath = Server.MapPath("~/Uploads/Resumes/");
                if (!Directory.Exists(folderPath))
                {
                    Directory.CreateDirectory(folderPath);
                }

                // Generate filename using roll number
                string fileExtension = Path.GetExtension(fuResume.FileName).ToLower();
                string fileName = rollNo + fileExtension;
                string filePath = Path.Combine(folderPath, fileName);
                string relativePath = "~/Uploads/Resumes/" + fileName;

                // Delete existing resume if it exists
                string oldResumePath = "";
                using (SqlConnection con = new SqlConnection(conStr))
                {
                    string query = "SELECT Resume FROM tbl_Students WHERE StudentID = @StudentID";
                    SqlCommand cmd = new SqlCommand(query, con);
                    cmd.Parameters.AddWithValue("@StudentID", studentId);
                    con.Open();
                    object result = cmd.ExecuteScalar();
                    if (result != null)
                    {
                        oldResumePath = result.ToString();
                    }
                    con.Close();
                }

                if (!string.IsNullOrEmpty(oldResumePath))
                {
                    try
                    {
                        string oldFullPath = Server.MapPath(oldResumePath);
                        if (File.Exists(oldFullPath))
                        {
                            File.Delete(oldFullPath);
                        }
                    }
                    catch (Exception ex)
                    {
                        System.Diagnostics.Debug.WriteLine("Error deleting old resume: " + ex.Message);
                    }
                }

                // Save the file
                fuResume.SaveAs(filePath);

                // Update database with resume path
                using (SqlConnection con = new SqlConnection(conStr))
                {
                    string query = "UPDATE tbl_Students SET Resume = @Resume WHERE StudentID = @StudentID";
                    SqlCommand cmd = new SqlCommand(query, con);
                    cmd.Parameters.AddWithValue("@Resume", relativePath);
                    cmd.Parameters.AddWithValue("@StudentID", studentId);
                    con.Open();
                    int rowsAffected = cmd.ExecuteNonQuery();
                    con.Close();

                    if (rowsAffected > 0)
                    {
                        ShowMessage("Resume uploaded successfully!", "success");

                        // Refresh the grid to show updated resume status
                        LoadStudentsWithSearch(txtSearch.Text.Trim());
                    }
                    else
                    {
                        ShowMessage("Failed to update database.", "error");
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error uploading resume: " + ex.Message, "error");
                System.Diagnostics.Debug.WriteLine("Error in UploadResumeForStudent: " + ex.Message);
            }
        }

        private void ShowMessage(string message, string type)
        {
            lblMessage.Text = message;
            pnlMessage.Visible = true;

            switch (type.ToLower())
            {
                case "success":
                    pnlMessage.CssClass = "message-panel message-success";
                    break;
                case "error":
                    pnlMessage.CssClass = "message-panel message-error";
                    break;
                default:
                    pnlMessage.CssClass = "message-panel message-info";
                    break;
            }
        }
    }
}