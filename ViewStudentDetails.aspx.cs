using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI;

namespace Placement_Automation
{
    public partial class ViewStudentDetails : System.Web.UI.Page
    {
        string conStr = ConfigurationManager.ConnectionStrings["PlacementConnectionString"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            // Check if student is logged in
            if (Session["UserID"] == null || Session["UserRole"] == null || Convert.ToInt32(Session["UserRole"]) != 3)
            {
                Response.Redirect("Login.aspx");
                return;
            }

            if (!IsPostBack)
            {
                LoadStudentDetails();
            }
        }

        private void LoadStudentDetails()
        {
            try
            {
                string username = Session["UserName"].ToString();

                using (SqlConnection con = new SqlConnection(conStr))
                {
                    // Get student details using username (which should match Register_No or Roll_No)
                    string query = @"
                        SELECT s.*, u.Email as UserEmail
                        FROM tbl_Students s
                        INNER JOIN tbl_User u ON u.Username = s.Roll_No OR u.Username = s.Register_No
                        WHERE u.Username = @Username";

                    SqlCommand cmd = new SqlCommand(query, con);
                    cmd.Parameters.AddWithValue("@Username", username);

                    con.Open();
                    SqlDataReader reader = cmd.ExecuteReader();

                    if (reader.Read())
                    {
                        lblFullName.Text = reader["FullName"].ToString();
                        lblRegisterNo.Text = reader["Register_No"].ToString();
                        lblRollNo.Text = reader["Roll_No"].ToString();
                        lblGender.Text = reader["Gender"].ToString();
                        lblContactNo.Text = reader["Contact_No"].ToString();
                        lblAadharNo.Text = reader["Aadhar_No"].ToString();
                        lblCommunity.Text = reader["Community"].ToString();
                        lblCourse.Text = reader["Course"].ToString();
                        lblDepartment.Text = reader["Department"].ToString();
                        lblYear.Text = reader["Year"].ToString() + GetYearSuffix(reader["Year"].ToString());
                        lblBatch.Text = reader["Batch"].ToString();
                        lbl10thPercent.Text = reader["10th_Percentage"] != DBNull.Value ? Convert.ToDecimal(reader["10th_Percentage"]).ToString("F2") + "%" : "N/A";
                        lbl12thPercent.Text = reader["12th_Percentage"] != DBNull.Value ? Convert.ToDecimal(reader["12th_Percentage"]).ToString("F2") + "%" : "N/A";
                        lblCGPA.Text = reader["CGPA"] != DBNull.Value ? Convert.ToDecimal(reader["CGPA"]).ToString("F2") : "N/A";
                        lblBacklogs.Text = reader["No_of_Backlogs"] != DBNull.Value ? reader["No_of_Backlogs"].ToString() : "0";
                        lblEmail.Text = reader["UserEmail"].ToString();

                        // Resume
                        if (reader["Resume"] != DBNull.Value && !string.IsNullOrEmpty(reader["Resume"].ToString()))
                        {
                            hlResume.NavigateUrl = ResolveUrl(reader["Resume"].ToString());
                            hlResume.Visible = true;
                            lblNoResume.Visible = false;
                        }
                        else
                        {
                            hlResume.Visible = false;
                            lblNoResume.Visible = true;
                        }
                    }
                    else
                    {
                        ShowMessage("Student details not found. Please contact your department coordinator.", true);
                    }
                    reader.Close();
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading details: " + ex.Message, true);
            }
        }

        private string GetYearSuffix(string year)
        {
            switch (year)
            {
                case "1": return "st Year";
                case "2": return "nd Year";
                case "3": return "rd Year";
                default: return "th Year";
            }
        }

        private void ShowMessage(string message, bool isError)
        {
            lblMessage.Text = message;
            pnlMessage.Visible = true;
            pnlMessage.CssClass = isError ? "msg error" : "msg success";
        }
    }
}