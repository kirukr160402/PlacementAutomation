using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI.WebControls;

namespace Placement_Automation  // Changed from PlacementAutomation to Placement_Automation
{
    public partial class ViewStudent : System.Web.UI.Page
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
                if (Request.QueryString["ID"] != null)
                {
                    int studentId = Convert.ToInt32(Request.QueryString["ID"]);
                    hfStudentID.Value = studentId.ToString();
                    LoadStudentData(studentId);
                }
                else if (Request.QueryString["StudentID"] != null) // Alternative parameter name
                {
                    int studentId = Convert.ToInt32(Request.QueryString["StudentID"]);
                    hfStudentID.Value = studentId.ToString();
                    LoadStudentData(studentId);
                }
                else
                {
                    Response.Redirect("DepartmentDashboard.aspx");
                }
            }
        }

        private void LoadStudentData(int studentId)
        {
            try
            {
                using (SqlConnection con = new SqlConnection(conStr))
                {
                    string query = @"SELECT * FROM tbl_Students WHERE StudentID = @StudentID";
                    SqlCommand cmd = new SqlCommand(query, con);
                    cmd.Parameters.AddWithValue("@StudentID", studentId);

                    con.Open();
                    SqlDataReader reader = cmd.ExecuteReader();

                    if (reader.Read())
                    {
                        // Verify that this student belongs to the coordinator's department
                        string studentDept = reader["Department"].ToString();
                        if (studentDept != userDepartment)
                        {
                            Response.Redirect("Unauthorized.aspx");
                            return;
                        }

                        // Personal Info
                        string fullName = reader["FullName"].ToString();
                        lblFullName.Text = fullName;
                        lblFullNameValue.Text = fullName;

                        string regNo = reader["Register_No"].ToString();
                        lblRegisterNo.Text = regNo;
                        lblRegisterNoValue.Text = regNo;

                        lblRollNo.Text = reader["Roll_No"].ToString();
                        lblGender.Text = reader["Gender"].ToString();
                        lblAadhar.Text = reader["Aadhar_No"].ToString();
                        lblCommunity.Text = reader["Community"].ToString();

                        // Contact Info
                        lblContact.Text = reader["Contact_No"].ToString();
                        lblEmail.Text = reader["Email"].ToString();

                        // Academic Info
                        string dept = reader["Department"].ToString();
                        lblDepartment.Text = dept;
                        lblDepartmentValue.Text = dept;

                        lblCourse.Text = reader["Course"].ToString();

                        string year = reader["Year"].ToString();
                        lblYear.Text = GetYearText(year);
                        lblYearValue.Text = GetYearText(year);

                        lblBatch.Text = reader["Batch"] != DBNull.Value ? reader["Batch"].ToString() : "-";

                        // Academic Performance
                        decimal tenth = reader["10th_Percentage"] != DBNull.Value ? Convert.ToDecimal(reader["10th_Percentage"]) : 0;
                        decimal twelfth = reader["12th_Percentage"] != DBNull.Value ? Convert.ToDecimal(reader["12th_Percentage"]) : 0;
                        decimal cgpa = reader["CGPA"] != DBNull.Value ? Convert.ToDecimal(reader["CGPA"]) : 0;

                        lbl10th.Text = tenth > 0 ? tenth.ToString("F2") + "%" : "-";
                        lbl12th.Text = twelfth > 0 ? twelfth.ToString("F2") + "%" : "-";
                        lblCGPA.Text = cgpa > 0 ? cgpa.ToString("F2") : "-";

                        // Set progress bars
                        if (tenth > 0) progress10th.Style["width"] = (tenth / 100 * 100) + "%";
                        if (twelfth > 0) progress12th.Style["width"] = (twelfth / 100 * 100) + "%";
                        if (cgpa > 0) progressCGPA.Style["width"] = (cgpa / 10 * 100) + "%";

                        // Check if student is placed (you can modify this logic based on your placement table)
                        CheckPlacementStatus(studentId);

                        // Handle resume
                        string resume = reader["Resume"] != DBNull.Value ? reader["Resume"].ToString() : "";

                        if (!string.IsNullOrEmpty(resume))
                        {
                            // Log the resume path for debugging (optional)
                            System.Diagnostics.Debug.WriteLine("Resume path from DB: " + resume);

                            // Check if the file exists on the server
                            string physicalPath = Server.MapPath(resume);
                            System.Diagnostics.Debug.WriteLine("Physical path: " + physicalPath);

                            if (System.IO.File.Exists(physicalPath))
                            {
                                // File exists - set the link
                                lnkResume.NavigateUrl = ResolveUrl(resume);
                                lnkResume.Text = "📄 View Resume (" + System.IO.Path.GetFileName(resume) + ")";
                                lnkResume.Visible = true;
                                lblNoResume.Visible = false;

                                System.Diagnostics.Debug.WriteLine("Resume found and linked");
                            }
                            else
                            {
                                // File doesn't exist at the path
                                System.Diagnostics.Debug.WriteLine("Resume file not found at: " + physicalPath);

                                // Try to find the file by roll number (common fallback)
                                string rollNo = reader["Roll_No"].ToString();
                                string resumesFolder = Server.MapPath("~/Uploads/Resumes/");

                                if (System.IO.Directory.Exists(resumesFolder))
                                {
                                    string[] matchingFiles = System.IO.Directory.GetFiles(resumesFolder, rollNo + "*.pdf");

                                    if (matchingFiles.Length > 0)
                                    {
                                        // Found a matching file
                                        string fileName = System.IO.Path.GetFileName(matchingFiles[0]);
                                        string correctedPath = "~/Uploads/Resumes/" + fileName;

                                        lnkResume.NavigateUrl = ResolveUrl(correctedPath);
                                        lnkResume.Text = "📄 View Resume (" + fileName + ")";
                                        lnkResume.Visible = true;
                                        lblNoResume.Visible = false;

                                        System.Diagnostics.Debug.WriteLine("Found matching file: " + fileName);
                                    }
                                    else
                                    {
                                        // No file found
                                        lnkResume.Visible = false;
                                        lblNoResume.Visible = true;
                                        lblNoResume.Text = "Resume file not found on server";

                                        System.Diagnostics.Debug.WriteLine("No matching resume files found for roll no: " + rollNo);
                                    }
                                }
                                else
                                {
                                    lnkResume.Visible = false;
                                    lblNoResume.Visible = true;
                                }
                            }
                        }
                        else
                        {
                            // No resume path in database
                            lnkResume.Visible = false;
                            lblNoResume.Visible = true;
                            lblNoResume.Text = "No resume uploaded";

                            System.Diagnostics.Debug.WriteLine("No resume path in database");
                        }
                    }
                    else
                    {
                        ShowMessage("Student record not found", false);
                    }
                    reader.Close();
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading student data: " + ex.Message, false);
                System.Diagnostics.Debug.WriteLine("Error loading student data: " + ex.ToString());
            }
        }

        private void CheckPlacementStatus(int studentId)
        {
            try
            {
                using (SqlConnection con = new SqlConnection(conStr))
                {
                    string query = @"SELECT COUNT(*) FROM tbl_Placements 
                                   WHERE StudentID = @StudentID 
                                   AND (Status = 'Placed' OR Status = 'Accepted')";

                    SqlCommand cmd = new SqlCommand(query, con);
                    cmd.Parameters.AddWithValue("@StudentID", studentId);

                    con.Open();
                    int count = (int)cmd.ExecuteScalar();

                    if (count > 0)
                    {
                        lblStatusBadge.Visible = true;
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Error checking placement status: " + ex.Message);
            }
        }

        private string GetYearText(string year)
        {
            switch (year)
            {
                case "1": return "1st Year";
                case "2": return "2nd Year";
                case "3": return "3rd Year";
                default: return year + " Year";
            }
        }

        protected void btnEdit_Click(object sender, EventArgs e)
        {
            Response.Redirect("EditStudent.aspx?ID=" + hfStudentID.Value);
        }

        protected void btnConfirmDelete_Click(object sender, EventArgs e)
        {
            try
            {
                // First check if student has any placements or applications
                using (SqlConnection con = new SqlConnection(conStr))
                {
                    con.Open();

                    // Check for placements
                    string checkPlacements = "SELECT COUNT(*) FROM tbl_Placements WHERE StudentID = @StudentID";
                    SqlCommand cmdCheck = new SqlCommand(checkPlacements, con);
                    cmdCheck.Parameters.AddWithValue("@StudentID", hfStudentID.Value);
                    int placementCount = (int)cmdCheck.ExecuteScalar();

                    if (placementCount > 0)
                    {
                        ShowMessage("Cannot delete student with existing placement records.", false);
                        return;
                    }

                    // Check for drive applications
                    string checkApplications = "SELECT COUNT(*) FROM tbl_DriveApplications WHERE StudentID = @StudentID";
                    cmdCheck = new SqlCommand(checkApplications, con);
                    cmdCheck.Parameters.AddWithValue("@StudentID", hfStudentID.Value);
                    int appCount = (int)cmdCheck.ExecuteScalar();

                    if (appCount > 0)
                    {
                        ShowMessage("Cannot delete student with existing drive applications.", false);
                        return;
                    }

                    // If no dependencies, delete the student
                    string query = "DELETE FROM tbl_Students WHERE StudentID = @StudentID";
                    SqlCommand cmd = new SqlCommand(query, con);
                    cmd.Parameters.AddWithValue("@StudentID", hfStudentID.Value);

                    int rowsAffected = cmd.ExecuteNonQuery();

                    if (rowsAffected > 0)
                    {
                        string script = @"<script>showSuccessDialog('Student record deleted successfully!');</script>";
                        ClientScript.RegisterStartupScript(this.GetType(), "Success", script);
                    }
                    else
                    {
                        ShowMessage("Failed to delete student record.", false);
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error deleting student: " + ex.Message, false);
            }
        }

        protected void btnBack_Click(object sender, EventArgs e)
        {
            Response.Redirect("DepartmentDashboard.aspx");
        }

        private void ShowMessage(string message, bool isSuccess)
        {
            pnlMessage.Visible = true;
            lblMessage.Text = message;
            pnlMessage.CssClass = isSuccess ? "message-panel message-success" : "message-panel message-error";
        }
    }
}