using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;

namespace Placement_Automation
{
    public partial class AddUser : System.Web.UI.Page
    {
        string conStr = ConfigurationManager.ConnectionStrings["PlacementConnectionString"].ConnectionString;
        private int currentUserId = 0;
        private int currentUserRole = 0;

        protected void Page_Load(object sender, EventArgs e)
        {
            // Check if user is logged in and is Placement Coordinator (Role ID = 1)
            if (Session["UserID"] == null || Session["UserRole"] == null)
            {
                Response.Redirect("Login.aspx");
                return;
            }

            currentUserId = Convert.ToInt32(Session["UserID"]);
            currentUserRole = Convert.ToInt32(Session["UserRole"]);

            // Only Placement Coordinator (Role ID = 1) can access this page
            if (currentUserRole != 1)
            {
                Response.Redirect("Unauthorized.aspx");
                return;
            }

            if (!IsPostBack)
            {
                LoadUsers();
            }
        }

        protected void ddlUserRole_SelectedIndexChanged(object sender, EventArgs e)
        {
            // Show department dropdown only for Department Coordinator role
            if (ddlUserRole.SelectedValue == "2")
            {
                divDepartment.Visible = true;
            }
            else
            {
                divDepartment.Visible = false;
                ddlDepartment.SelectedIndex = 0;
            }
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            try
            {
                if (!ValidateForm())
                    return;

                using (SqlConnection con = new SqlConnection(conStr))
                {
                    string query = @"INSERT INTO tbl_User (Username, Password, FullName, Email, UserRole, Department) 
                                   VALUES (@Username, @Password, @FullName, @Email, @UserRole, @Department)";

                    SqlCommand cmd = new SqlCommand(query, con);
                    cmd.Parameters.AddWithValue("@Username", txtUsername.Text.Trim());
                    cmd.Parameters.AddWithValue("@Password", txtPassword.Text.Trim());
                    cmd.Parameters.AddWithValue("@FullName", txtFullName.Text.Trim());
                    cmd.Parameters.AddWithValue("@Email", txtEmail.Text.Trim());
                    cmd.Parameters.AddWithValue("@UserRole", Convert.ToInt32(ddlUserRole.SelectedValue));

                    if (ddlUserRole.SelectedValue == "2" && !string.IsNullOrEmpty(ddlDepartment.SelectedValue))
                    {
                        cmd.Parameters.AddWithValue("@Department", ddlDepartment.SelectedValue);
                    }
                    else
                    {
                        cmd.Parameters.AddWithValue("@Department", DBNull.Value);
                    }

                    con.Open();
                    int rowsAffected = cmd.ExecuteNonQuery();

                    if (rowsAffected > 0)
                    {
                        string roleName = ddlUserRole.SelectedValue == "1" ? "Placement Coordinator" : "Department Coordinator";
                        ShowMessage("User added successfully! Role: " + roleName, false);
                        ClearForm();
                        LoadUsers();
                    }
                    else
                    {
                        ShowMessage("Failed to add user. Please try again.", true);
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
                    string query = @"UPDATE tbl_User 
                                   SET FullName = @FullName, 
                                       Email = @Email, 
                                       UserRole = @UserRole, 
                                       Department = @Department";

                    // Check if username should be updated (only if it was changed)
                    if (!string.IsNullOrEmpty(txtUsername.Text) && txtUsername.Enabled)
                    {
                        query += ", Username = @Username";
                    }

                    // Only update password if a new one is provided and it's not the placeholder
                    if (!string.IsNullOrEmpty(txtPassword.Text) && txtPassword.Text != "••••••••")
                    {
                        query += ", Password = @Password";
                    }

                    query += " WHERE UserID = @UserID";

                    SqlCommand cmd = new SqlCommand(query, con);
                    cmd.Parameters.AddWithValue("@FullName", txtFullName.Text.Trim());
                    cmd.Parameters.AddWithValue("@Email", txtEmail.Text.Trim());
                    cmd.Parameters.AddWithValue("@UserRole", Convert.ToInt32(ddlUserRole.SelectedValue));
                    cmd.Parameters.AddWithValue("@UserID", userId);

                    // Add username parameter if username field is enabled
                    if (!string.IsNullOrEmpty(txtUsername.Text) && txtUsername.Enabled)
                    {
                        cmd.Parameters.AddWithValue("@Username", txtUsername.Text.Trim());
                    }

                    // Handle department
                    if (ddlUserRole.SelectedValue == "2" && !string.IsNullOrEmpty(ddlDepartment.SelectedValue))
                    {
                        cmd.Parameters.AddWithValue("@Department", ddlDepartment.SelectedValue);
                    }
                    else
                    {
                        cmd.Parameters.AddWithValue("@Department", DBNull.Value);
                    }

                    // Add password parameter only if new password is provided and not placeholder
                    if (!string.IsNullOrEmpty(txtPassword.Text) && txtPassword.Text != "••••••••")
                    {
                        cmd.Parameters.AddWithValue("@Password", txtPassword.Text.Trim());
                    }

                    con.Open();
                    int rowsAffected = cmd.ExecuteNonQuery();

                    if (rowsAffected > 0)
                    {
                        ShowMessage("User updated successfully!", false);
                        ResetEditMode();
                        ClearForm();
                        LoadUsers();
                    }
                    else
                    {
                        ShowMessage("Failed to update user.", true);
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

        protected void btnCancelEdit_Click(object sender, EventArgs e)
        {
            ResetEditMode();
            ClearForm();
        }

        protected void btnReset_Click(object sender, EventArgs e)
        {
            ClearForm();
        }

        private void LoadUsers()
        {
            try
            {
                using (SqlConnection con = new SqlConnection(conStr))
                {
                    // Only fetch users with role 1 (Placement Coordinator) and 2 (Department Coordinator)
                    // Exclude role 3 (Students) and current user
                    string query = @"
                        SELECT UserID, Username, Password, FullName, Email, UserRole, Department,
                               CASE 
                                   WHEN UserRole = 1 THEN 'Placement Coordinator'
                                   WHEN UserRole = 2 THEN 'Department Coordinator'
                                   ELSE 'Unknown'
                               END as RoleName
                        FROM tbl_User
                        WHERE UserRole IN (1, 2)
                          AND UserID != @CurrentUserId
                        ORDER BY UserRole, FullName";

                    SqlCommand cmd = new SqlCommand(query, con);
                    cmd.Parameters.AddWithValue("@CurrentUserId", currentUserId);

                    SqlDataAdapter da = new SqlDataAdapter(cmd);
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    // Clean up department names if needed
                    foreach (DataRow row in dt.Rows)
                    {
                        if (row["Department"] != DBNull.Value && !string.IsNullOrEmpty(row["Department"].ToString()))
                        {
                            string dept = row["Department"].ToString();
                            if (dept == "Computer Sciencs")
                                row["Department"] = "Computer Science";
                        }
                        else
                        {
                            row["Department"] = "—";
                        }
                    }

                    gvUsers.DataSource = dt;
                    gvUsers.DataBind();
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading users: " + ex.Message, true);
            }
        }

        protected void gvUsers_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvUsers.PageIndex = e.NewPageIndex;
            LoadUsers();
        }

        protected void gvUsers_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            int userId = Convert.ToInt32(e.CommandArgument);

            if (e.CommandName == "EditUser")
            {
                LoadUserForEdit(userId);
            }
            else if (e.CommandName == "DeleteUser")
            {
                // Get the user name for the confirmation message
                string userName = "";
                foreach (GridViewRow row in gvUsers.Rows)
                {
                    if (row.RowType == DataControlRowType.DataRow)
                    {
                        int rowUserId = Convert.ToInt32(gvUsers.DataKeys[row.RowIndex].Value);
                        if (rowUserId == userId)
                        {
                            userName = row.Cells[1].Text;
                            break;
                        }
                    }
                }

                // Show delete confirmation dialog
                string script = "showDeleteConfirm(" + userId + ", '" + userName.Replace("'", "\\'") + "');";
                ClientScript.RegisterStartupScript(this.GetType(), "ConfirmDelete", script, true);
            }
        }

        private void LoadUserForEdit(int userId)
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

                        // Load all fields
                        txtFullName.Text = reader["FullName"].ToString();
                        txtUsername.Text = reader["Username"].ToString();
                        txtUsername.Enabled = true; // Allow username change during edit

                        // Don't load the actual password for security - show placeholder instead
                        txtPassword.Text = "";
                        txtPassword.Attributes["placeholder"] = "Enter new password (leave blank to keep current)";
                        txtPassword.TextMode = TextBoxMode.Password;

                        txtEmail.Text = reader["Email"].ToString();

                        int userRole = Convert.ToInt32(reader["UserRole"]);
                        ddlUserRole.SelectedValue = userRole.ToString();
                        ddlUserRole.Enabled = true; // Allow role change

                        if (userRole == 2 && reader["Department"] != DBNull.Value)
                        {
                            divDepartment.Visible = true;
                            string dept = reader["Department"].ToString();
                            if (dept == "Computer Sciencs")
                                dept = "Computer Science";

                            if (ddlDepartment.Items.FindByValue(dept) != null)
                            {
                                ddlDepartment.SelectedValue = dept;
                            }
                        }
                        else
                        {
                            divDepartment.Visible = false;
                            ddlDepartment.SelectedIndex = 0;
                        }

                        // Change button visibility for edit mode
                        btnSave.Visible = false;
                        btnUpdate.Visible = true;
                        btnCancelEdit.Visible = true;
                        btnReset.Visible = false;

                        ShowMessage("Edit mode: Update the user details. Leave password blank to keep current password.", false);
                    }
                    reader.Close();
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading user details: " + ex.Message, true);
            }
        }

        // Handle postback for delete confirmation
        protected void Page_PreRender(object sender, EventArgs e)
        {
            // Check for delete postback
            string target = Request.Params["__EVENTTARGET"];
            string arg = Request.Params["__EVENTARGUMENT"];

            if (target == "DeleteUser" && !string.IsNullOrEmpty(arg))
            {
                int userId = Convert.ToInt32(arg);
                DeleteUser(userId);
            }
        }

        private void DeleteUser(int userId)
        {
            try
            {
                using (SqlConnection con = new SqlConnection(conStr))
                {
                    if (userId == currentUserId)
                    {
                        ShowMessage("You cannot delete your own account.", true);
                        return;
                    }

                    string query = "DELETE FROM tbl_User WHERE UserID = @UserID AND UserRole IN (1, 2)";
                    SqlCommand cmd = new SqlCommand(query, con);
                    cmd.Parameters.AddWithValue("@UserID", userId);

                    con.Open();
                    int rowsAffected = cmd.ExecuteNonQuery();
                    con.Close();

                    if (rowsAffected > 0)
                    {
                        ShowMessage("User deleted successfully!", false);
                        LoadUsers();
                        ResetEditMode();
                        ClearForm();
                    }
                    else
                    {
                        ShowMessage("User not found or cannot be deleted.", true);
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error deleting user: " + ex.Message, true);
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

            if (string.IsNullOrEmpty(txtPassword.Text.Trim()) && btnSave.Visible)
            {
                ShowMessage("Please enter password.", true);
                return false;
            }

            if (string.IsNullOrEmpty(txtEmail.Text.Trim()))
            {
                ShowMessage("Please enter email address.", true);
                return false;
            }

            if (string.IsNullOrEmpty(ddlUserRole.SelectedValue))
            {
                ShowMessage("Please select user role.", true);
                return false;
            }

            if (ddlUserRole.SelectedValue == "2" && string.IsNullOrEmpty(ddlDepartment.SelectedValue))
            {
                ShowMessage("Please select department for Department Coordinator.", true);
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
            txtPassword.Attributes["placeholder"] = "Enter password";
            btnSave.Visible = true;
            btnUpdate.Visible = false;
            btnCancelEdit.Visible = false;
            btnReset.Visible = true;
            divDepartment.Visible = false;
            ddlDepartment.SelectedIndex = 0;
        }

        private void ClearForm()
        {
            txtFullName.Text = "";
            txtUsername.Text = "";
            txtPassword.Text = "";
            txtEmail.Text = "";
            ddlUserRole.SelectedIndex = 0;
            ddlDepartment.SelectedIndex = 0;
            divDepartment.Visible = false;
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