using System;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Text;
using System.Configuration;
using System.Text.RegularExpressions;
using System.Collections.Generic;

namespace Placement_Automation
{
    public partial class AddStudent : System.Web.UI.Page
    {
        string conStr = ConfigurationManager.ConnectionStrings["PlacementConnectionString"].ConnectionString;
        private string userDepartment = string.Empty;
        private string userFullName = string.Empty;

        protected void Page_Load(object sender, EventArgs e)
        {
            // Check if user is logged in
            if (Session["UserID"] == null)
            {
                Response.Redirect("Login.aspx");
                return;
            }

            // Get department from session
            if (Session["CoordinatorDepartment"] != null)
            {
                userDepartment = Session["CoordinatorDepartment"].ToString();
                txtDepartment.Text = userDepartment;
                lblDepartment.Text = userDepartment;
            }

            // Get coordinator name
            if (Session["FullName"] != null)
            {
                userFullName = Session["FullName"].ToString();
            }

            if (!IsPostBack)
            {
                // Restore active tab
                string activeTab = hfActiveTab.Value;
                if (activeTab == "excel")
                {
                    string script = "switchTab('excel');";
                    ClientScript.RegisterStartupScript(this.GetType(), "RestoreTab", script, true);
                }
            }
        }

        #region Single Student Registration

        protected void btnAddStudent_Click(object sender, EventArgs e)
        {
            try
            {
                // Validation
                if (!ValidateForm())
                    return;

                // Save Resume
                string resumePath = SaveResume();

                // Insert into Database
                using (SqlConnection con = new SqlConnection(conStr))
                {
                    string query = @"INSERT INTO tbl_Students
                            (FullName, Register_No, Roll_No, Gender, Course, Department, Year, Batch,
                             Contact_No, Email, Aadhar_No, Community,
                             [10th_Percentage], [12th_Percentage], CGPA, No_of_Backlogs, Resume, CreatedDate)
                             VALUES
                            (@FullName,@Register,@Roll,@Gender,@Course,@Dept,@Year,@Batch,
                             @Contact,@Email,@Aadhar,@Community,@Tenth,@Twelfth,@CGPA,@Backlogs,@Resume, GETDATE())";

                    SqlCommand cmd = new SqlCommand(query, con);

                    cmd.Parameters.AddWithValue("@FullName", txtStudentName.Text);
                    cmd.Parameters.AddWithValue("@Register", txtRegisterNo.Text);
                    cmd.Parameters.AddWithValue("@Roll", txtRollNo.Text);
                    cmd.Parameters.AddWithValue("@Gender", RBGender.SelectedValue);
                    cmd.Parameters.AddWithValue("@Course", ddlCourse.SelectedValue);
                    cmd.Parameters.AddWithValue("@Dept", userDepartment);
                    cmd.Parameters.AddWithValue("@Year", ddlYear.SelectedValue);
                    cmd.Parameters.AddWithValue("@Batch", string.IsNullOrEmpty(ddlBatch.SelectedValue) ? (object)DBNull.Value : ddlBatch.SelectedValue);
                    cmd.Parameters.AddWithValue("@Contact", txtContactNo.Text);
                    cmd.Parameters.AddWithValue("@Email", txtEmail.Text);
                    cmd.Parameters.AddWithValue("@Aadhar", txtAadharNo.Text);
                    cmd.Parameters.AddWithValue("@Community", ddlCommunity.SelectedValue);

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
                        string successMessage = "Hello " + txtStudentName.Text + "!\n\n" +
                                               "Registration completed successfully.\n\n" +
                                               "Register Number: " + txtRegisterNo.Text + "\n" +
                                               "Roll Number: " + txtRollNo.Text + "\n" +
                                               "Department: " + userDepartment;

                        string escapedMessage = successMessage.Replace("'", "\\'").Replace("\n", "\\n");
                        ClientScript.RegisterStartupScript(this.GetType(), "ShowSuccess",
                            "showSuccessDialog('" + escapedMessage + "');", true);

                        ClearForm();
                    }
                }
            }
            catch (SqlException sqlEx)
            {
                string errorMsg = string.Empty;
                if (sqlEx.Number == 2627 || sqlEx.Number == 2601)
                {
                    errorMsg = "Duplicate entry detected! Roll Number, Register Number, or Aadhar already exists.";
                }
                else
                {
                    errorMsg = "Database error: " + sqlEx.Message;
                }
                ClientScript.RegisterStartupScript(this.GetType(), "ShowError", "showErrorDialog('" + errorMsg.Replace("'", "\\'") + "');", true);
            }
            catch (Exception ex)
            {
                ClientScript.RegisterStartupScript(this.GetType(), "ShowError", "showErrorDialog('" + ex.Message.Replace("'", "\\'") + "');", true);
            }
        }

        private bool ValidateForm()
        {
            if (string.IsNullOrEmpty(txtStudentName.Text) ||
                string.IsNullOrEmpty(txtRegisterNo.Text) ||
                string.IsNullOrEmpty(txtRollNo.Text) ||
                string.IsNullOrEmpty(txtContactNo.Text) ||
                string.IsNullOrEmpty(txtEmail.Text) ||
                string.IsNullOrEmpty(txtAadharNo.Text) ||
                RBGender.SelectedValue == "" ||
                ddlCourse.SelectedValue == "" ||
                ddlYear.SelectedValue == "" ||
                ddlCommunity.SelectedValue == "" ||
                !fuResume.HasFile)
            {
                ClientScript.RegisterStartupScript(this.GetType(), "ShowError", "showErrorDialog('Please fill all required fields.');", true);
                return false;
            }

            if (Path.GetExtension(fuResume.FileName).ToLower() != ".pdf")
            {
                ClientScript.RegisterStartupScript(this.GetType(), "ShowError", "showErrorDialog('Resume must be a PDF file.');", true);
                return false;
            }

            if (fuResume.PostedFile.ContentLength > 5 * 1024 * 1024)
            {
                ClientScript.RegisterStartupScript(this.GetType(), "ShowError", "showErrorDialog('Resume file size must be less than 5MB.');", true);
                return false;
            }

            return true;
        }

        private string SaveResume()
        {
            string folder = Server.MapPath("~/Uploads/Resumes/");
            if (!Directory.Exists(folder))
                Directory.CreateDirectory(folder);

            string rollNo = txtRollNo.Text.Trim();
            string fileExtension = Path.GetExtension(fuResume.FileName).ToLower();
            string fileName = rollNo + fileExtension;
            string fullPath = Path.Combine(folder, fileName);

            if (File.Exists(fullPath))
                File.Delete(fullPath);

            fuResume.SaveAs(fullPath);
            return "~/Uploads/Resumes/" + fileName;
        }

        private void ClearForm()
        {
            txtStudentName.Text = "";
            txtRegisterNo.Text = "";
            txtRollNo.Text = "";
            RBGender.SelectedValue = "";
            ddlCourse.SelectedIndex = 0;
            ddlYear.SelectedIndex = 0;
            ddlBatch.SelectedIndex = 0;
            txtContactNo.Text = "";
            txtEmail.Text = "";
            txtAadharNo.Text = "";
            ddlCommunity.SelectedIndex = 0;
            txt10thPercent.Text = "";
            txt12thPercent.Text = "";
            txtCGPA.Text = "";
            txtBacklogs.Text = "0";
        }

        #endregion

        #region CSV Import

        protected void btnImportExcel_Click(object sender, EventArgs e)
        {
            // Check if file is selected
            if (!fuExcel.HasFile)
            {
                ClientScript.RegisterStartupScript(this.GetType(), "ShowError", "showErrorDialog('Please select a CSV file to upload.');", true);
                return;
            }

            // Check file extension
            string fileExtension = Path.GetExtension(fuExcel.FileName).ToLower();
            if (fileExtension != ".csv")
            {
                ClientScript.RegisterStartupScript(this.GetType(), "ShowError", "showErrorDialog('Please upload a CSV file. File extension: " + fileExtension + "');", true);
                return;
            }

            try
            {
                // Read the file content first to debug
                string tempPath = Server.MapPath("~/Uploads/Temp/");
                if (!Directory.Exists(tempPath))
                    Directory.CreateDirectory(tempPath);

                string savedFilePath = tempPath + Guid.NewGuid().ToString() + "_" + fuExcel.FileName;
                fuExcel.SaveAs(savedFilePath);

                // Read the file to see what's in it
                string[] allLines = File.ReadAllLines(savedFilePath);

                // Check if file has content
                if (allLines.Length == 0)
                {
                    ClientScript.RegisterStartupScript(this.GetType(), "ShowError", "showErrorDialog('The CSV file is empty.');", true);
                    File.Delete(savedFilePath);
                    return;
                }

                // Check header row
                string headerLine = allLines[0];
                ClientScript.RegisterStartupScript(this.GetType(), "Debug1", "showErrorDialog('CSV has " + allLines.Length + " lines. Header: " + headerLine.Substring(0, Math.Min(100, headerLine.Length)) + "');", true);

                // Parse CSV
                DataTable dtStudents = ReadCSVFileDebug(savedFilePath);

                File.Delete(savedFilePath);

                if (dtStudents == null || dtStudents.Rows.Count == 0)
                {
                    ClientScript.RegisterStartupScript(this.GetType(), "ShowError", "showErrorDialog('No data rows found in the CSV file. Found " + (dtStudents == null ? "null" : dtStudents.Rows.Count.ToString()) + " rows.');", true);
                    return;
                }

                // Show column info
                string columns = "";
                foreach (DataColumn col in dtStudents.Columns)
                {
                    columns += col.ColumnName + ", ";
                }

                ClientScript.RegisterStartupScript(this.GetType(), "Debug2", "showErrorDialog('Found " + dtStudents.Rows.Count + " rows. Columns: " + columns + "');", true);

                // Continue with import...
                int successCount = 0;
                int errorCount = 0;
                StringBuilder errors = new StringBuilder();
                StringBuilder successList = new StringBuilder();

                foreach (DataRow row in dtStudents.Rows)
                {
                    try
                    {
                        // Get values with debug
                        string fullName = GetSafeString(row, "FullName");
                        string registerNo = GetSafeString(row, "Register_No");
                        string rollNo = GetSafeString(row, "Roll_No");
                        string gender = GetSafeString(row, "Gender");
                        string course = GetSafeString(row, "Course");
                        string year = GetSafeString(row, "Year");
                        string contactNo = GetSafeString(row, "Contact_No");
                        string email = GetSafeString(row, "Email");
                        string aadharNo = GetSafeString(row, "Aadhar_No");
                        string community = GetSafeString(row, "Community");
                        string batch = GetSafeString(row, "Batch");
                        string tenthPercent = GetSafeString(row, "10th_Percentage");
                        string twelfthPercent = GetSafeString(row, "12th_Percentage");
                        string cgpa = GetSafeString(row, "CGPA");
                        string backlogs = GetSafeString(row, "No_of_Backlogs");

                        // Validate required fields
                        List<string> missingFields = new List<string>();
                        if (string.IsNullOrEmpty(fullName)) missingFields.Add("FullName");
                        if (string.IsNullOrEmpty(registerNo)) missingFields.Add("Register_No");
                        if (string.IsNullOrEmpty(rollNo)) missingFields.Add("Roll_No");
                        if (string.IsNullOrEmpty(gender)) missingFields.Add("Gender");
                        if (string.IsNullOrEmpty(course)) missingFields.Add("Course");
                        if (string.IsNullOrEmpty(year)) missingFields.Add("Year");
                        if (string.IsNullOrEmpty(contactNo)) missingFields.Add("Contact_No");
                        if (string.IsNullOrEmpty(email)) missingFields.Add("Email");
                        if (string.IsNullOrEmpty(aadharNo)) missingFields.Add("Aadhar_No");
                        if (string.IsNullOrEmpty(community)) missingFields.Add("Community");

                        if (missingFields.Count > 0)
                        {
                            errorCount++;
                            errors.AppendLine("Row " + (dtStudents.Rows.IndexOf(row) + 2) + ": Missing - " + string.Join(", ", missingFields.ToArray()));
                            continue;
                        }

                        // Insert into database
                        using (SqlConnection con = new SqlConnection(conStr))
                        {
                            string query = @"INSERT INTO tbl_Students
                            (FullName, Register_No, Roll_No, Gender, Course, Department, Year, Batch,
                             Contact_No, Email, Aadhar_No, Community,
                             [10th_Percentage], [12th_Percentage], CGPA, No_of_Backlogs, CreatedDate)
                             VALUES
                            (@FullName, @Register, @Roll, @Gender, @Course, @Dept, @Year, @Batch,
                             @Contact, @Email, @Aadhar, @Community, @Tenth, @Twelfth, @CGPA, @Backlogs, GETDATE())";

                            SqlCommand cmd = new SqlCommand(query, con);

                            cmd.Parameters.AddWithValue("@FullName", fullName);
                            cmd.Parameters.AddWithValue("@Register", registerNo);
                            cmd.Parameters.AddWithValue("@Roll", rollNo);
                            cmd.Parameters.AddWithValue("@Gender", gender);
                            cmd.Parameters.AddWithValue("@Course", course);
                            cmd.Parameters.AddWithValue("@Dept", userDepartment);
                            cmd.Parameters.AddWithValue("@Year", year);
                            cmd.Parameters.AddWithValue("@Batch", string.IsNullOrEmpty(batch) ? (object)DBNull.Value : batch);
                            cmd.Parameters.AddWithValue("@Contact", contactNo);
                            cmd.Parameters.AddWithValue("@Email", email);
                            cmd.Parameters.AddWithValue("@Aadhar", aadharNo);
                            cmd.Parameters.AddWithValue("@Community", community);

                            decimal tenth;
                            cmd.Parameters.AddWithValue("@Tenth", decimal.TryParse(tenthPercent, out tenth) ? (object)tenth : DBNull.Value);

                            decimal twelfth;
                            cmd.Parameters.AddWithValue("@Twelfth", decimal.TryParse(twelfthPercent, out twelfth) ? (object)twelfth : DBNull.Value);

                            decimal cgpaValue;
                            cmd.Parameters.AddWithValue("@CGPA", decimal.TryParse(cgpa, out cgpaValue) ? (object)cgpaValue : DBNull.Value);

                            int backlogsValue;
                            cmd.Parameters.AddWithValue("@Backlogs", int.TryParse(backlogs, out backlogsValue) ? (object)backlogsValue : DBNull.Value);

                            con.Open();
                            int result = cmd.ExecuteNonQuery();

                            if (result > 0)
                            {
                                successCount++;
                                successList.AppendLine("✓ " + fullName + " (" + rollNo + ")");
                            }
                            else
                            {
                                errorCount++;
                                errors.AppendLine("Row " + (dtStudents.Rows.IndexOf(row) + 2) + ": Insert returned 0 rows");
                            }
                        }
                    }
                    catch (SqlException sqlEx)
                    {
                        errorCount++;
                        if (sqlEx.Number == 2627 || sqlEx.Number == 2601)
                        {
                            errors.AppendLine("Row " + (dtStudents.Rows.IndexOf(row) + 2) + ": Duplicate Roll/Register number");
                        }
                        else
                        {
                            errors.AppendLine("Row " + (dtStudents.Rows.IndexOf(row) + 2) + ": DB Error - " + sqlEx.Message);
                        }
                    }
                    catch (Exception ex)
                    {
                        errorCount++;
                        errors.AppendLine("Row " + (dtStudents.Rows.IndexOf(row) + 2) + ": " + ex.Message);
                    }
                }

                // Show result
                string resultMessage = "";
                if (successCount > 0)
                {
                    resultMessage = "Successfully imported: " + successCount + " student(s)\n\n";
                    resultMessage += "Imported:\n" + successList.ToString();
                }

                if (errorCount > 0)
                {
                    resultMessage += "\n\nFailed: " + errorCount + " student(s)\n\n";
                    resultMessage += "Errors:\n" + errors.ToString();
                }

                string escapedMessage = resultMessage.Replace("'", "\\'").Replace("\n", "\\n").Replace("\r", "");

                if (errorCount > 0 && successCount == 0)
                {
                    ClientScript.RegisterStartupScript(this.GetType(), "ShowResult",
                        "showErrorDialog('" + escapedMessage + "');", true);
                }
                else
                {
                    ClientScript.RegisterStartupScript(this.GetType(), "ShowResult",
                        "showSuccessDialog('" + escapedMessage + "');", true);
                }
            }
            catch (Exception ex)
            {
                ClientScript.RegisterStartupScript(this.GetType(), "ShowError",
                    "showErrorDialog('Error: " + ex.Message.Replace("'", "\\'") + "');", true);
            }
        }

        private DataTable ReadCSVFileDebug(string filePath)
        {
            DataTable dt = new DataTable();

            try
            {
                string[] lines = File.ReadAllLines(filePath);

                if (lines.Length > 0)
                {
                    // Parse headers
                    string[] headers = lines[0].Split(',');
                    for (int i = 0; i < headers.Length; i++)
                    {
                        string header = headers[i].Trim().Replace("\"", "");
                        dt.Columns.Add(header);
                    }

                    // Parse data rows
                    for (int i = 1; i < lines.Length; i++)
                    {
                        if (!string.IsNullOrEmpty(lines[i].Trim()))
                        {
                            string[] values = lines[i].Split(',');
                            DataRow row = dt.NewRow();

                            for (int j = 0; j < values.Length && j < dt.Columns.Count; j++)
                            {
                                row[j] = values[j].Trim().Replace("\"", "");
                            }
                            dt.Rows.Add(row);
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("ReadCSVFileDebug Error: " + ex.Message);
            }

            return dt;
        }

        private string GetSafeString(DataRow row, string columnName)
        {
            if (row.Table.Columns.Contains(columnName) && row[columnName] != DBNull.Value)
                return row[columnName].ToString().Trim();
            return string.Empty;
        }

        private bool IsDuplicateExists(string rollNo, string registerNo)
        {
            using (SqlConnection con = new SqlConnection(conStr))
            {
                string query = "SELECT COUNT(*) FROM tbl_Students WHERE Roll_No = @RollNo OR Register_No = @RegisterNo";
                SqlCommand cmd = new SqlCommand(query, con);
                cmd.Parameters.AddWithValue("@RollNo", rollNo);
                cmd.Parameters.AddWithValue("@RegisterNo", registerNo);

                con.Open();
                int count = (int)cmd.ExecuteScalar();
                return count > 0;
            }
        }

        private bool InsertStudent(string fullName, string registerNo, string rollNo, string gender,
            string course, string year, string batch, string contactNo, string email, string aadharNo,
            string community, string tenthPercent, string twelfthPercent, string cgpa, string backlogs)
        {
            try
            {
                using (SqlConnection con = new SqlConnection(conStr))
                {
                    string query = @"INSERT INTO tbl_Students
                            (FullName, Register_No, Roll_No, Gender, Course, Department, Year, Batch,
                             Contact_No, Email, Aadhar_No, Community,
                             [10th_Percentage], [12th_Percentage], CGPA, No_of_Backlogs, CreatedDate)
                             VALUES
                            (@FullName, @Register, @Roll, @Gender, @Course, @Dept, @Year, @Batch,
                             @Contact, @Email, @Aadhar, @Community, @Tenth, @Twelfth, @CGPA, @Backlogs, GETDATE())";

                    SqlCommand cmd = new SqlCommand(query, con);

                    cmd.Parameters.AddWithValue("@FullName", fullName);
                    cmd.Parameters.AddWithValue("@Register", registerNo);
                    cmd.Parameters.AddWithValue("@Roll", rollNo);
                    cmd.Parameters.AddWithValue("@Gender", gender);
                    cmd.Parameters.AddWithValue("@Course", course);
                    cmd.Parameters.AddWithValue("@Dept", userDepartment);
                    cmd.Parameters.AddWithValue("@Year", year);
                    cmd.Parameters.AddWithValue("@Batch", string.IsNullOrEmpty(batch) ? (object)DBNull.Value : batch);
                    cmd.Parameters.AddWithValue("@Contact", contactNo);
                    cmd.Parameters.AddWithValue("@Email", email);
                    cmd.Parameters.AddWithValue("@Aadhar", aadharNo);
                    cmd.Parameters.AddWithValue("@Community", community);

                    // Parse numeric values
                    decimal tenth;
                    cmd.Parameters.AddWithValue("@Tenth", decimal.TryParse(tenthPercent, out tenth) ? (object)tenth : DBNull.Value);

                    decimal twelfth;
                    cmd.Parameters.AddWithValue("@Twelfth", decimal.TryParse(twelfthPercent, out twelfth) ? (object)twelfth : DBNull.Value);

                    decimal cgpaValue;
                    cmd.Parameters.AddWithValue("@CGPA", decimal.TryParse(cgpa, out cgpaValue) ? (object)cgpaValue : DBNull.Value);

                    int backlogsValue;
                    cmd.Parameters.AddWithValue("@Backlogs", int.TryParse(backlogs, out backlogsValue) ? (object)backlogsValue : DBNull.Value);

                    con.Open();
                    int result = cmd.ExecuteNonQuery();
                    return result > 0;
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Insert Error: " + ex.Message);
                return false;
            }
        }

        private void ShowImportResult(int successCount, int errorCount, string successList, string errorList)
        {
            string resultMessage = "";

            if (successCount > 0)
            {
                resultMessage = "Successfully imported: " + successCount + " student(s)\n\n";
                resultMessage += "Imported Students:\n" + successList + "\n";
            }

            if (errorCount > 0)
            {
                resultMessage += "\nFailed: " + errorCount + " student(s)\n\n";
                resultMessage += "Errors:\n" + errorList;
            }

            // Escape the message for JavaScript
            string escapedMessage = resultMessage.Replace("\\", "\\\\").Replace("'", "\\'").Replace("\n", "\\n").Replace("\r", "");

            if (errorCount > 0 && successCount == 0)
            {
                ClientScript.RegisterStartupScript(this.GetType(), "ShowResult",
                    "showErrorDialog('" + escapedMessage + "');", true);
            }
            else
            {
                ClientScript.RegisterStartupScript(this.GetType(), "ShowResult",
                    "showSuccessDialog('" + escapedMessage + "');", true);
            }
        }

        protected void btnClearExcel_Click(object sender, EventArgs e)
        {
            fuExcel.Dispose();
            ClientScript.RegisterStartupScript(this.GetType(), "ClearMessage",
                "document.getElementById('selectedFileName').innerHTML = '';", true);
        }

        #endregion
    }
}