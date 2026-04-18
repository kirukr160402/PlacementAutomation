using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Placement_Automation
{
    public partial class Login : System.Web.UI.Page
    {
        string conStr = ConfigurationManager.ConnectionStrings["PlacementConnectionString"].ConnectionString;

        // User Roles Enum
        public enum UserRole
        {
            PlacementCoordinator = 1,
            DepartmentCoordinator = 2,
            Student = 3
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                // Check for remember me cookie
                if (Request.Cookies["UserPreferences"] != null)
                {
                    HttpCookie userCookie = Request.Cookies["UserPreferences"];
                    if (userCookie["Username"] != null)
                    {
                        txtUsername.Text = userCookie["Username"];
                        chkRememberMe.Checked = true;
                    }
                }
            }
        }

        protected void btnLogin_Click(object sender, EventArgs e)
        {
            try
            {
                // Show loader
                ClientScript.RegisterStartupScript(this.GetType(), "ShowLoader", "showLoader();", true);

                string username = txtUsername.Text.Trim();
                string password = txtPassword.Text.Trim();

                // Validation
                if (string.IsNullOrEmpty(username) || string.IsNullOrEmpty(password))
                {
                    ShowMessage("Please enter username and password", false);
                    return;
                }

                // Authenticate user and get role from database
                UserAuthResult authResult = AuthenticateUser(username, password);

                if (authResult.IsAuthenticated)
                {
                    // Get user details for session
                    UserDetails user = GetUserDetails(authResult.UserId);

                    // Set session variables
                    Session["UserID"] = authResult.UserId;
                    Session["Username"] = username;
                    Session["UserRole"] = authResult.UserRole;
                    Session["UserRoleName"] = GetRoleName(authResult.UserRole);
                    Session["FullName"] = user.FullName;
                    Session["Email"] = user.Email;
                    Session["Department"] = user.Department;

                    // Set cookie if remember me is checked
                    if (chkRememberMe.Checked)
                    {
                        HttpCookie userCookie = new HttpCookie("UserPreferences");
                        userCookie["Username"] = username;
                        userCookie.Expires = DateTime.Now.AddDays(30);
                        Response.Cookies.Add(userCookie);
                    }
                    else
                    {
                        // Remove cookie if exists and remember me is not checked
                        if (Request.Cookies["UserPreferences"] != null)
                        {
                            HttpCookie userCookie = new HttpCookie("UserPreferences");
                            userCookie.Expires = DateTime.Now.AddDays(-1);
                            Response.Cookies.Add(userCookie);
                        }
                    }

                    // Redirect based on role
                    switch (authResult.UserRole)
                    {
                        case (int)UserRole.PlacementCoordinator:
                            Response.Redirect("Dashboard.aspx");
                            break;
                        case (int)UserRole.DepartmentCoordinator:
                            Response.Redirect("DepartmentDashboard.aspx");
                            break;
                        case (int)UserRole.Student:
                            Response.Redirect("StudentDashboard.aspx");
                            break;
                        default:
                            Response.Redirect("Login.aspx");
                            break;
                    }
                }
                else
                {
                    ShowMessage("Invalid username or password", false);
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Login error: " + ex.Message, false);
            }
            finally
            {
                // Hide loader
                ClientScript.RegisterStartupScript(this.GetType(), "HideLoader", "hideLoader();", true);
            }
        }

        private UserAuthResult AuthenticateUser(string username, string password)
        {
            UserAuthResult result = new UserAuthResult();
            result.IsAuthenticated = false;

            try
            {
                using (SqlConnection con = new SqlConnection(conStr))
                {
                    // Query WITHOUT IsActive
                    string query = @"SELECT UserID, UserRole FROM tbl_User 
                                    WHERE Username = @Username 
                                    AND Password = @Password";

                    SqlCommand cmd = new SqlCommand(query, con);
                    cmd.Parameters.AddWithValue("@Username", username);
                    cmd.Parameters.AddWithValue("@Password", password);

                    con.Open();
                    SqlDataReader reader = cmd.ExecuteReader();

                    if (reader.Read())
                    {
                        result.UserId = Convert.ToInt32(reader["UserID"]);
                        result.UserRole = Convert.ToInt32(reader["UserRole"]);
                        result.IsAuthenticated = true;
                    }
                    reader.Close();
                }
            }
            catch (Exception ex)
            {
                throw new Exception("Authentication error: " + ex.Message);
            }

            return result;
        }

        private UserDetails GetUserDetails(int userId)
        {
            UserDetails user = new UserDetails();

            try
            {
                using (SqlConnection con = new SqlConnection(conStr))
                {
                    string query = @"SELECT FullName, Email, Department FROM tbl_User 
                                    WHERE UserID = @UserID";

                    SqlCommand cmd = new SqlCommand(query, con);
                    cmd.Parameters.AddWithValue("@UserID", userId);

                    con.Open();
                    SqlDataReader reader = cmd.ExecuteReader();

                    if (reader.Read())
                    {
                        user.FullName = reader["FullName"] != DBNull.Value ? reader["FullName"].ToString() : "";
                        user.Email = reader["Email"] != DBNull.Value ? reader["Email"].ToString() : "";
                        user.Department = reader["Department"] != DBNull.Value ? reader["Department"].ToString() : "";
                    }
                    reader.Close();
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Error getting user details: " + ex.Message);
            }

            return user;
        }

        private string GetRoleName(int role)
        {
            switch (role)
            {
                case 1:
                    return "Placement Coordinator";
                case 2:
                    return "Department Coordinator";
                case 3:
                    return "Student";
                default:
                    return "Unknown";
            }
        }

        private void ShowMessage(string message, bool isSuccess)
        {
            pnlMessage.Visible = true;
            pnlMessage.CssClass = isSuccess ? "success-message" : "error-message";
            lblMessage.Text = message;
        }

        // Helper class for authentication result
        public class UserAuthResult
        {
            public bool IsAuthenticated { get; set; }
            public int UserId { get; set; }
            public int UserRole { get; set; }
        }

        // Helper class for user details
        public class UserDetails
        {
            public string FullName { get; set; }
            public string Email { get; set; }
            public string Department { get; set; }
        }
    }
}