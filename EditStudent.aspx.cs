using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.IO;
using System.Web.UI;

namespace Placement_Automation
{
    public partial class EditStudent : System.Web.UI.Page
    {
        string conStr = ConfigurationManager.ConnectionStrings["PlacementConnectionString"].ConnectionString;
        private string currentResumePath = "";
        private string userDepartment = string.Empty;
        private int currentUserId = 0;

        protected void Page_Load(object sender, EventArgs e)
        {
            // Check if user is logged in
            if (Session["UserId"] == null)
            {
                Response.Redirect("Login.aspx");
                return;
            }

            currentUserId = Convert.ToInt32(Session["UserId"]);

            // Check if user is Department Coordinator (UserRole = 2)
            if (Session["UserRole"] == null || Convert.ToInt32(Session["UserRole"]) != 2)
            {
                Response.Redirect("Unauthorized.aspx");
                return;
            }

            // Get the department of the logged-in coordinator from tbl_User
            if (Session["CoordinatorDepartment"] == null)
            {
                // Fetch department from tbl_User where UserRole = 2
                userDepartment = GetCoordinatorDepartment(currentUserId);
                if (string.IsNullOrEmpty(userDepartment))
                {
                    Response.Redirect("Unauthorized.aspx");
                    return;
                }
                Session["CoordinatorDepartment"] = userDepartment;
            }
            else
            {
                userDepartment = Session["CoordinatorDepartment"].ToString();
            }

            if (!IsPostBack)
            {
                // Get Student ID from query string
                int studentId = 0;

                if (Request.QueryString["ID"] != null)
                {
                    studentId = Convert.ToInt32(Request.QueryString["ID"]);
                }
                else if (Request.QueryString["StudentID"] != null)
                {
                    studentId = Convert.ToInt32(Request.QueryString["StudentID"]);
                }

                if (studentId > 0)
                {
                    hfStudentID.Value = studentId.ToString();

                    // Verify student belongs to coordinator's department before loading
                    if (VerifyStudentDepartment(studentId, userDepartment))
                    {
                        LoadStudentData(studentId);
                    }
                    else
                    {
                        // Student doesn't belong to coordinator's department
                        ShowMessage("You are not authorized to edit this student. This student belongs to a different department.", false);
                        // Redirect after 2 seconds using JavaScript
                        string script = "setTimeout(function(){ window.location.href = 'DepartmentDashboard.aspx'; }, 2000);";
                        ClientScript.RegisterStartupScript(this.GetType(), "Redirect", script, true);
                    }
                }
                else
                {
                    Response.Redirect("DepartmentDashboard.aspx");
                }
            }
        }

        /// <summary>
        /// Get the department of the coordinator from tbl_User
        /// UserRole = 2 for Department Coordinators
        /// </summary>
        private string GetCoordinatorDepartment(int userId)
        {
            try
            {
                using (SqlConnection con = new SqlConnection(conStr))
                {
                    string query = @"SELECT Department FROM tbl_User WHERE UserID = @UserId AND UserRole = 2";
                    SqlCommand cmd = new SqlCommand(query, con);
                    cmd.Parameters.AddWithValue("@UserId", userId);

                    con.Open();
                    object result = cmd.ExecuteScalar();
                    return result != null ? result.ToString() : string.Empty;
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Error getting coordinator department: " + ex.Message);
                return string.Empty;
            }
        }

        /// <summary>
        /// Verify that the student belongs to the specified department
        /// </summary>
        private bool VerifyStudentDepartment(int studentId, string department)
        {
            try
            {
                using (SqlConnection con = new SqlConnection(conStr))
                {
                    string query = "SELECT Department FROM tbl_Students WHERE StudentID = @StudentID";
                    SqlCommand cmd = new SqlCommand(query, con);
                    cmd.Parameters.AddWithValue("@StudentID", studentId);

                    con.Open();
                    object result = cmd.ExecuteScalar();

                    if (result != null)
                    {
                        string studentDept = result.ToString();
                        return string.Equals(studentDept, department, StringComparison.OrdinalIgnoreCase);
                    }
                    return false;
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Error verifying student department: " + ex.Message);
                return false;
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
                        // Double-check department verification
                        string studentDept = reader["Department"].ToString();
                        if (!string.Equals(studentDept, userDepartment, StringComparison.OrdinalIgnoreCase))
                        {
                            reader.Close();
                            Response.Redirect("Unauthorized.aspx");
                            return;
                        }

                        txtStudentName.Text = reader["FullName"].ToString();
                        txtRegisterNo.Text = reader["Register_No"].ToString();
                        txtRollNo.Text = reader["Roll_No"].ToString();

                        // Set Gender radio button
                        string gender = reader["Gender"].ToString();
                        if (gender == "Male")
                            RBGender.SelectedValue = "Male";
                        else if (gender == "Female")
                            RBGender.SelectedValue = "Female";

                        ddlCourse.SelectedValue = reader["Course"].ToString();
                        ddlDepartment.SelectedValue = reader["Department"].ToString();

                        // Make Department dropdown read-only (can't change department)
                        ddlDepartment.Enabled = false;
                        ddlDepartment.Attributes.Add("style", "background-color: #f1f5f9; cursor: not-allowed;");
                        ddlDepartment.Attributes.Add("title", "Department cannot be changed");

                        ddlYear.SelectedValue = reader["Year"].ToString();
                        ddlBatch.SelectedValue = reader["Batch"] != DBNull.Value ? reader["Batch"].ToString() : "";
                        txtContactNo.Text = reader["Contact_No"].ToString();
                        txtEmail.Text = reader["Email"].ToString();
                        txtAadharNo.Text = reader["Aadhar_No"].ToString();
                        ddlCommunity.SelectedValue = reader["Community"].ToString();
                        txt10thPercent.Text = reader["10th_Percentage"] != DBNull.Value ? reader["10th_Percentage"].ToString() : "";
                        txt12thPercent.Text = reader["12th_Percentage"] != DBNull.Value ? reader["12th_Percentage"].ToString() : "";
                        txtCGPA.Text = reader["CGPA"] != DBNull.Value ? reader["CGPA"].ToString() : "";
                        txtBacklogs.Text = reader["No_of_Backlogs"] != DBNull.Value ? reader["No_of_Backlogs"].ToString() : "0";

                        // Store current resume path
                        currentResumePath = reader["Resume"] != DBNull.Value ? reader["Resume"].ToString() : "";

                        // Display resume link properly
                        if (!string.IsNullOrEmpty(currentResumePath))
                        {
                            string fileName = Path.GetFileName(currentResumePath);
                            string resolvedUrl = ResolveUrl(currentResumePath);

                            lblCurrentResume.Text = "<strong>Current Resume:</strong> <a href='" + resolvedUrl +
                                                    "' target='_blank' style='color: #1976d2; text-decoration: none; font-weight: 500;'>📄 " +
                                                    fileName + "</a> (Click to view)";
                        }
                        else
                        {
                            lblCurrentResume.Text = "<span style='color: #999;'>No resume uploaded</span>";
                        }
                    }
                    else
                    {
                        reader.Close();
                        Response.Redirect("DepartmentDashboard.aspx");
                    }
                    reader.Close();
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading student data: " + ex.Message, false);
            }
        }

        protected void btnUpdate_Click(object sender, EventArgs e)
        {
            try
            {
                int studentId = Convert.ToInt32(hfStudentID.Value);

                // Verify again that this student belongs to the coordinator's department before update
                if (!VerifyStudentDepartment(studentId, userDepartment))
                {
                    ShowMessage("You are not authorized to edit this student.", false);
                    string script = "setTimeout(function(){ window.location.href = 'DepartmentDashboard.aspx'; }, 2000);";
                    ClientScript.RegisterStartupScript(this.GetType(), "Redirect", script, true);
                    return;
                }

                // Validation
                if (string.IsNullOrEmpty(txtStudentName.Text) ||
                    string.IsNullOrEmpty(txtRegisterNo.Text) ||
                    string.IsNullOrEmpty(txtRollNo.Text) ||
                    string.IsNullOrEmpty(txtContactNo.Text) ||
                    string.IsNullOrEmpty(txtEmail.Text) ||
                    string.IsNullOrEmpty(txtAadharNo.Text) ||
                    RBGender.SelectedValue == "" ||
                    ddlCourse.SelectedValue == "" ||
                    ddlDepartment.SelectedValue == "" ||
                    ddlYear.SelectedValue == "" ||
                    ddlCommunity.SelectedValue == "")
                {
                    ShowMessage("Please fill all required fields", false);
                    return;
                }

                // Validate contact number
                if (txtContactNo.Text.Length != 10 || !IsNumeric(txtContactNo.Text))
                {
                    ShowMessage("Contact number must be 10 digits", false);
                    return;
                }

                // Validate Aadhar number
                if (txtAadharNo.Text.Length != 12 || !IsNumeric(txtAadharNo.Text))
                {
                    ShowMessage("Aadhar number must be 12 digits", false);
                    return;
                }

                // Validate email
                if (!IsValidEmail(txtEmail.Text))
                {
                    ShowMessage("Please enter a valid email address", false);
                    return;
                }

                string resumePath = currentResumePath;

                // Handle new resume upload if provided
                if (fuResume.HasFile)
                {
                    string fileExt = Path.GetExtension(fuResume.FileName).ToLower();
                    if (fileExt != ".pdf" && fileExt != ".doc" && fileExt != ".docx")
                    {
                        ShowMessage("Resume must be PDF, DOC, or DOCX file", false);
                        return;
                    }

                    if (fuResume.PostedFile.ContentLength > 5 * 1024 * 1024)
                    {
                        ShowMessage("Resume file size must be less than 5MB", false);
                        return;
                    }

                    // Delete old resume if it exists
                    if (!string.IsNullOrEmpty(currentResumePath))
                    {
                        try
                        {
                            string oldFilePath = Server.MapPath(currentResumePath);
                            if (File.Exists(oldFilePath))
                            {
                                File.Delete(oldFilePath);
                            }
                        }
                        catch (Exception ex)
                        {
                            System.Diagnostics.Debug.WriteLine("Error deleting old resume: " + ex.Message);
                        }
                    }

                    // Save new resume - Use Roll No for filename
                    string folder = Server.MapPath("~/Uploads/Resumes/");
                    if (!Directory.Exists(folder))
                        Directory.CreateDirectory(folder);

                    string rollNo = txtRollNo.Text.Trim();
                    string fileExtension = Path.GetExtension(fuResume.FileName).ToLower();
                    string fileName = rollNo + fileExtension;
                    string fullPath = Path.Combine(folder, fileName);

                    // Delete if file with same name exists
                    if (File.Exists(fullPath))
                    {
                        File.Delete(fullPath);
                    }

                    fuResume.SaveAs(fullPath);
                    resumePath = "~/Uploads/Resumes/" + fileName;
                }

                using (SqlConnection con = new SqlConnection(conStr))
                {
                    string query = @"UPDATE tbl_Students SET
                                    FullName = @FullName,
                                    Register_No = @Register,
                                    Roll_No = @Roll,
                                    Gender = @Gender,
                                    Course = @Course,                                    
                                    Department = @Dept,
                                    Year = @Year,
                                    Batch = @Batch,
                                    Contact_No = @Contact,
                                    Email = @Email,
                                    Aadhar_No = @Aadhar,
                                    Community = @Community,
                                    [10th_Percentage] = @Tenth,
                                    [12th_Percentage] = @Twelfth,
                                    CGPA = @CGPA,
                                    No_of_Backlogs = @Backlogs,
                                    Resume = @Resume
                                    WHERE StudentID = @StudentID";

                    SqlCommand cmd = new SqlCommand(query, con);

                    cmd.Parameters.AddWithValue("@StudentID", studentId);
                    cmd.Parameters.AddWithValue("@FullName", txtStudentName.Text);
                    cmd.Parameters.AddWithValue("@Register", txtRegisterNo.Text);
                    cmd.Parameters.AddWithValue("@Roll", txtRollNo.Text);
                    cmd.Parameters.AddWithValue("@Gender", RBGender.SelectedValue);
                    cmd.Parameters.AddWithValue("@Course", ddlCourse.SelectedValue);
                    cmd.Parameters.AddWithValue("@Dept", ddlDepartment.SelectedValue);
                    cmd.Parameters.AddWithValue("@Year", ddlYear.SelectedValue);
                    cmd.Parameters.AddWithValue("@Batch", string.IsNullOrEmpty(ddlBatch.SelectedValue) ? (object)DBNull.Value : ddlBatch.SelectedValue);
                    cmd.Parameters.AddWithValue("@Contact", txtContactNo.Text);
                    cmd.Parameters.AddWithValue("@Email", txtEmail.Text);
                    cmd.Parameters.AddWithValue("@Aadhar", txtAadharNo.Text);
                    cmd.Parameters.AddWithValue("@Community", ddlCommunity.SelectedValue);

                    // Handle numeric values
                    decimal tenthPercent;
                    cmd.Parameters.AddWithValue("@Tenth", decimal.TryParse(txt10thPercent.Text, out tenthPercent) ? (object)tenthPercent : DBNull.Value);

                    decimal twelfthPercent;
                    cmd.Parameters.AddWithValue("@Twelfth", decimal.TryParse(txt12thPercent.Text, out twelfthPercent) ? (object)twelfthPercent : DBNull.Value);

                    decimal cgpa;
                    cmd.Parameters.AddWithValue("@CGPA", decimal.TryParse(txtCGPA.Text, out cgpa) ? (object)cgpa : DBNull.Value);

                    int backlogs;
                    cmd.Parameters.AddWithValue("@Backlogs", int.TryParse(txtBacklogs.Text, out backlogs) ? (object)backlogs : DBNull.Value);

                    cmd.Parameters.AddWithValue("@Resume", resumePath);

                    con.Open();
                    int rowsAffected = cmd.ExecuteNonQuery();

                    if (rowsAffected > 0)
                    {
                        // Update current path after successful save
                        currentResumePath = resumePath;
                        ShowMessage("Student record updated successfully!", true);
                    }
                    else
                    {
                        ShowMessage("Failed to update student record.", false);
                    }
                }
            }
            catch (SqlException sqlEx)
            {
                // Handle unique constraint violations
                if (sqlEx.Number == 2627 || sqlEx.Number == 2601)
                {
                    if (sqlEx.Message.Contains("Register_No"))
                        ShowMessage("Register Number already exists!", false);
                    else if (sqlEx.Message.Contains("Aadhar_No"))
                        ShowMessage("Aadhar Number already exists!", false);
                    else if (sqlEx.Message.Contains("Roll_No"))
                        ShowMessage("Roll Number already exists!", false);
                    else
                        ShowMessage("Duplicate entry detected!", false);
                }
                else
                {
                    ShowMessage("Database error: " + sqlEx.Message, false);
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error: " + ex.Message, false);
            }
        }

        protected void btnCancel_Click(object sender, EventArgs e)
        {
            Response.Redirect("DepartmentDashboard.aspx");
        }

        private bool IsNumeric(string text)
        {
            foreach (char c in text)
            {
                if (!char.IsDigit(c))
                    return false;
            }
            return true;
        }

        private bool IsValidEmail(string email)
        {
            try
            {
                var addr = new System.Net.Mail.MailAddress(email);
                return addr.Address == email;
            }
            catch
            {
                return false;
            }
        }

        private void ShowMessage(string message, bool isSuccess)
        {
            string script = isSuccess ?
                "showSuccessDialog('" + message.Replace("'", "\\'") + "');" :
                "showErrorDialog('" + message.Replace("'", "\\'") + "');";

            ClientScript.RegisterStartupScript(this.GetType(), "ShowMessage", script, true);
        }
    }
}