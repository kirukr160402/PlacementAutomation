using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;

namespace Placement_Automation
{
    public partial class AddStudentUser : System.Web.UI.Page
    {
        string conStr = ConfigurationManager.ConnectionStrings["PlacementConnectionString"].ConnectionString;
        private string userDepartment = string.Empty;
        private int userRole = 0;
        private int currentUserId = 0;

        protected void Page_Load(object sender, EventArgs e)
        {
            // Check if user is logged in
            if (Session["UserID"] == null || Session["UserRole"] == null)
            {
                Response.Redirect("Login.aspx");
                return;
            }

            currentUserId = Convert.ToInt32(Session["UserID"]);
            userRole = Convert.ToInt32(Session["UserRole"]);

            // Only Department Coordinators (Role ID = 2) can access this page
            if (userRole != 2)
            {
                Response.Redirect("Unauthorized.aspx");
                return;
            }

            if (!IsPostBack)
            {
                // Get department from session
                if (Session["CoordinatorDepartment"] != null && !string.IsNullOrEmpty(Session["CoordinatorDepartment"].ToString()))
                {
                    userDepartment = Session["CoordinatorDepartment"].ToString();
                    hfDepartment.Value = userDepartment;

                    // Set the department dropdown to the coordinator's department
                    ddlDepartment.Items.Clear();
                    ddlDepartment.Items.Add(new ListItem(userDepartment, userDepartment));
                    ddlDepartment.SelectedValue = userDepartment;
                }
                else
                {
                    // Fallback: get department from database
                    LoadUserDepartment();
                }

                LoadStudents();
            }
        }

        private void LoadUserDepartment()
        {
            try
            {
                using (SqlConnection con = new SqlConnection(conStr))
                {
                    string query = "SELECT Department FROM tbl_User WHERE UserID = @UserID";
                    SqlCommand cmd = new SqlCommand(query, con);
                    cmd.Parameters.AddWithValue("@UserID", currentUserId);

                    con.Open();
                    object result = cmd.ExecuteScalar();
                    if (result != DBNull.Value && result != null && !string.IsNullOrEmpty(result.ToString()))
                    {
                        userDepartment = result.ToString();
                        hfDepartment.Value = userDepartment;

                        // Store in session for future use
                        Session["CoordinatorDepartment"] = userDepartment;

                        ddlDepartment.Items.Clear();
                        ddlDepartment.Items.Add(new ListItem(userDepartment, userDepartment));
                        ddlDepartment.SelectedValue = userDepartment;
                    }
                    else
                    {
                        ShowMessage("Your department is not assigned. Please contact the Placement Coordinator.", true);
                    }
                    con.Close();
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading department: " + ex.Message, true);
            }
        }

        private void LoadStudents()
        {
            try
            {
                if (string.IsNullOrEmpty(hfDepartment.Value))
                {
                    return;
                }

                using (SqlConnection con = new SqlConnection(conStr))
                {
                    string query = @"
                        SELECT UserID, Username, Password, FullName, Email, Department
                        FROM tbl_User
                        WHERE UserRole = 3 
                          AND Department = @Department
                        ORDER BY FullName";

                    SqlCommand cmd = new SqlCommand(query, con);
                    cmd.Parameters.AddWithValue("@Department", hfDepartment.Value);

                    SqlDataAdapter da = new SqlDataAdapter(cmd);
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    gvStudents.DataSource = dt;
                    gvStudents.DataBind();
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading students: " + ex.Message, true);
            }
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            try
            {
                if (!ValidateForm())
                    return;

                if (string.IsNullOrEmpty(hfDepartment.Value))
                {
                    ShowMessage("Department not assigned. Please contact Placement Coordinator.", true);
                    return;
                }

                using (SqlConnection con = new SqlConnection(conStr))
                {
                    string query = @"INSERT INTO tbl_User (Username, Password, FullName, Email, UserRole, Department) 
                                   VALUES (@Username, @Password, @FullName, @Email, @UserRole, @Department)";

                    SqlCommand cmd = new SqlCommand(query, con);
                    cmd.Parameters.AddWithValue("@Username", txtUsername.Text.Trim());
                    cmd.Parameters.AddWithValue("@Password", txtPassword.Text.Trim());
                    cmd.Parameters.AddWithValue("@FullName", txtFullName.Text.Trim());
                    cmd.Parameters.AddWithValue("@Email", txtEmail.Text.Trim());
                    cmd.Parameters.AddWithValue("@UserRole", 3); // UserRole = 3 for Students
                    cmd.Parameters.AddWithValue("@Department", hfDepartment.Value);

                    con.Open();
                    int rowsAffected = cmd.ExecuteNonQuery();

                    if (rowsAffected > 0)
                    {
                        ShowMessage("Student added successfully!", false);
                        ClearForm();
                        LoadStudents();
                    }
                    else
                    {
                        ShowMessage("Failed to add student. Please try again.", true);
                    }
                }
            }
            catch (SqlException sqlEx)
            {
                if (sqlEx.Number == 2627 || sqlEx.Number == 2601)
                {
                    ShowMessage("Username already exists. Please choose a different username.", true);
                }
                else
                {
                    ShowMessage("Database error: " + sqlEx.Message, true);
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error: " + ex.Message, true);
            }
        }

        protected void btnUpdate_Click(object sender, EventArgs e)
        {
            try
            {
                int userId = Convert.ToInt32(hfUserID.Value);

                using (SqlConnection con = new SqlConnection(conStr))
                {
                    // Always update password with the value from textbox (which is now visible)
                    string query = @"UPDATE tbl_User 
                           SET FullName = @FullName, 
                               Email = @Email, 
                                Username = @Username,
                               Password = @Password
                           WHERE UserID = @UserID";

                    SqlCommand cmd = new SqlCommand(query, con);
                    cmd.Parameters.AddWithValue("@Username", txtUsername.Text.Trim());
                    cmd.Parameters.AddWithValue("@FullName", txtFullName.Text.Trim());
                    cmd.Parameters.AddWithValue("@Email", txtEmail.Text.Trim());
                    cmd.Parameters.AddWithValue("@Password", txtPassword.Text.Trim());
                    cmd.Parameters.AddWithValue("@UserID", userId);

                    con.Open();
                    int rowsAffected = cmd.ExecuteNonQuery();
                    con.Close();

                    if (rowsAffected > 0)
                    {
                        ShowMessage("Student updated successfully!", false);
                        ResetEditMode();
                        ClearForm();
                        LoadStudents();
                    }
                    else
                    {
                        ShowMessage("Failed to update student.", true);
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error: " + ex.Message, true);
            }
        }

        protected void btnCancelEdit_Click(object sender, EventArgs e)
        {
            ResetEditMode();
            ClearForm();
        }

        protected void btnReset_Click(object sender, EventArgs e)
        {
            ClearForm();
        }

        protected void gvStudents_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvStudents.PageIndex = e.NewPageIndex;
            LoadStudents();
        }

        protected void gvStudents_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            int userId = Convert.ToInt32(e.CommandArgument);

            if (e.CommandName == "EditStudent")
            {
                LoadStudentForEdit(userId);
            }
            else if (e.CommandName == "DeleteStudent")
            {
                // Store the user ID to delete
                hfUserID.Value = userId.ToString();

                // Get the user name for the confirmation message
                string userName = "";
                foreach (GridViewRow row in gvStudents.Rows)
                {
                    if (Convert.ToInt32(gvStudents.DataKeys[row.RowIndex].Value) == userId)
                    {
                        userName = row.Cells[1].Text;
                        break;
                    }
                }

                // Show delete confirmation dialog via JavaScript
                string script = "confirmDelete('" + userName.Replace("'", "\\'") + "');";
                ClientScript.RegisterStartupScript(this.GetType(), "ConfirmDelete", script, true);
            }
        }

        private void LoadStudentForEdit(int userId)
        {
            try
            {
                using (SqlConnection con = new SqlConnection(conStr))
                {
                    string query = "SELECT * FROM tbl_User WHERE UserID = @UserID";
                    SqlCommand cmd = new SqlCommand(query, con);
                    cmd.Parameters.AddWithValue("@UserID", userId);

                    con.Open();
                    SqlDataReader reader = cmd.ExecuteReader();

                    if (reader.Read())
                    {
                        hfUserID.Value = userId.ToString();
                        hfEditMode.Value = "true";

                        txtFullName.Text = reader["FullName"].ToString();
                        txtUsername.Text = reader["Username"].ToString();
                        txtUsername.Enabled = true;
                        txtEmail.Text = reader["Email"].ToString();

                        // FIX: Show the existing password in the textbox
                        string existingPassword = reader["Password"].ToString();
                        txtPassword.Text = existingPassword;

                        // Make password visible as text instead of dots for editing
                        txtPassword.TextMode = TextBoxMode.SingleLine;

                        // Change button visibility
                        btnSave.Visible = false;
                        btnUpdate.Visible = true;
                        btnCancelEdit.Visible = true;
                        btnReset.Visible = false;

                        ShowMessage("Edit mode: Update the student details. You can modify the password if needed.", false);
                    }
                    reader.Close();
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading student details: " + ex.Message, true);
            }
        }

        protected void btnConfirmDelete_Click(object sender, EventArgs e)
        {
            int userId = Convert.ToInt32(hfUserID.Value);
            if (userId > 0)
            {
                DeleteStudent(userId);
            }
        }

        private void DeleteStudent(int userId)
        {
            try
            {
                using (SqlConnection con = new SqlConnection(conStr))
                {
                    // Prevent deleting own account
                    if (userId == currentUserId)
                    {
                        ShowMessage("You cannot delete your own account.", true);
                        return;
                    }

                    string query = "DELETE FROM tbl_User WHERE UserID = @UserID AND UserRole = 3";
                    SqlCommand cmd = new SqlCommand(query, con);
                    cmd.Parameters.AddWithValue("@UserID", userId);

                    con.Open();
                    int rowsAffected = cmd.ExecuteNonQuery();
                    con.Close();

                    if (rowsAffected > 0)
                    {
                        ShowMessage("Student deleted successfully!", false);
                        LoadStudents();
                        ResetEditMode();
                        ClearForm();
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

        private bool ValidateForm()
        {
            if (string.IsNullOrEmpty(txtFullName.Text.Trim()))
            {
                ShowMessage("Please enter full name.", true);
                return false;
            }

            if (string.IsNullOrEmpty(txtUsername.Text.Trim()))
            {
                ShowMessage("Please enter username.", true);
                return false;
            }

            if (string.IsNullOrEmpty(txtPassword.Text.Trim()))
            {
                ShowMessage("Please enter password.", true);
                return false;
            }

            if (string.IsNullOrEmpty(txtEmail.Text.Trim()))
            {
                ShowMessage("Please enter email address.", true);
                return false;
            }

            if (!txtEmail.Text.Contains("@") || !txtEmail.Text.Contains("."))
            {
                ShowMessage("Please enter a valid email address.", true);
                return false;
            }

            return true;
        }

        private void ResetEditMode()
        {
            hfUserID.Value = "0";
            hfEditMode.Value = "false";
            txtUsername.Enabled = true;
            btnSave.Visible = true;
            btnUpdate.Visible = false;
            btnCancelEdit.Visible = false;
            btnReset.Visible = true;
        }

        private void ClearForm()
        {
            txtFullName.Text = "";
            txtUsername.Text = "";
            txtPassword.Text = "";
            txtEmail.Text = "";
        }

        private void ShowMessage(string message, bool isError)
        {
            lblMessage.Text = message;
            pnlMessage.Visible = true;
            pnlMessage.CssClass = isError ? "msg error" : "msg success";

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