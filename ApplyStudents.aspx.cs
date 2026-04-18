using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Placement_Automation
{
    public partial class ApplyStudents : System.Web.UI.Page
    {
        string conStr = ConfigurationManager.ConnectionStrings["PlacementConnectionString"].ConnectionString;
        private string userDepartment = string.Empty;
        private int driveId = 0;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserId"] == null || Session["CoordinatorDepartment"] == null)
            {
                Response.Redirect("Login.aspx");
            }

            // Check if user is Department Coordinator (Role ID = 2)
            if (Session["UserRole"] != null && Convert.ToInt32(Session["UserRole"]) != 2)
            {
                Response.Redirect("Unauthorized.aspx");
            }

            userDepartment = Session["CoordinatorDepartment"].ToString();

            if (!IsPostBack)
            {
                if (Request.QueryString["DriveID"] != null)
                {
                    driveId = Convert.ToInt32(Request.QueryString["DriveID"]);
                    hfDriveID.Value = driveId.ToString();
                    LoadDriveDetails();
                    LoadStudents();
                }
                else
                {
                    Response.Redirect("DepartmentDashboard.aspx");
                }
            }
        }

        private void LoadDriveDetails()
        {
            try
            {
                using (SqlConnection con = new SqlConnection(conStr))
                {
                    string query = @"
                        SELECT d.Company_Name, d.Date, d.Location, d.Course, d.Gender 
                        FROM tbl_Drive d
                        WHERE d.DriveId = @DriveID";

                    SqlCommand cmd = new SqlCommand(query, con);
                    cmd.Parameters.AddWithValue("@DriveID", hfDriveID.Value);

                    con.Open();
                    SqlDataReader reader = cmd.ExecuteReader();
                    if (reader.Read())
                    {
                        lblCompany.Text = reader["Company_Name"].ToString();
                        lblDate.Text = Convert.ToDateTime(reader["Date"]).ToString("dd-MMM-yyyy");
                        lblLocation.Text = reader["Location"].ToString();
                        lblCourse.Text = reader["Course"].ToString();
                        lblGender.Text = reader["Gender"].ToString();
                    }
                    reader.Close();
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading drive details: " + ex.Message, false);
            }
        }

        private void LoadStudents()
        {
            try
            {
                DataTable dt = new DataTable();
                using (SqlConnection con = new SqlConnection(conStr))
                {
                    string query = @"
                        SELECT 
                            s.StudentId,
                            s.Register_No as RegisterNumber,
                            s.FullName,
                            s.Gender,
                            s.Year,
                            s.CGPA,
                            s.Contact_No as MobileNumber,
                            s.Email,
                            s.Department
                        FROM tbl_Students s
                        WHERE s.Department = @Department
                        AND s.StudentId NOT IN (
                            SELECT StudentID FROM tbl_DriveApplications 
                            WHERE DriveID = @DriveID
                        )
                        ORDER BY s.FullName";

                    SqlDataAdapter da = new SqlDataAdapter(query, con);
                    da.SelectCommand.Parameters.AddWithValue("@Department", userDepartment);
                    da.SelectCommand.Parameters.AddWithValue("@DriveID", hfDriveID.Value);
                    da.Fill(dt);
                }

                gvStudents.DataSource = dt;
                gvStudents.DataBind();

                // Update student count
                if (studentCount != null)
                {
                    studentCount.InnerText = dt.Rows.Count + " students available";
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading students: " + ex.Message, false);
                System.Diagnostics.Debug.WriteLine("Error in LoadStudents: " + ex.Message);
            }
        }

        protected void gvStudents_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            if (e.Row.RowType == DataControlRowType.DataRow)
            {
                DataRowView rowView = (DataRowView)e.Row.DataItem;

                // Check if CGPA is below threshold
                if (rowView["CGPA"] != DBNull.Value)
                {
                    decimal cgpa = Convert.ToDecimal(rowView["CGPA"]);
                    if (cgpa < 6.0m)
                    {
                        e.Row.BackColor = System.Drawing.Color.LightYellow;
                    }
                }
            }
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            try
            {
                DataTable dt = new DataTable();
                using (SqlConnection con = new SqlConnection(conStr))
                {
                    string query = @"
                        SELECT 
                            s.StudentId,
                            s.Register_No as RegisterNumber,
                            s.FullName,
                            s.Gender,
                            s.Year,
                            s.CGPA,
                            s.Contact_No as MobileNumber,
                            s.Email,
                            s.Department
                        FROM tbl_Students s
                        WHERE s.Department = @Department
                        AND (s.FullName LIKE '%' + @Search + '%' 
                             OR s.Register_No LIKE '%' + @Search + '%')
                        AND s.StudentId NOT IN (
                            SELECT StudentID FROM tbl_DriveApplications 
                            WHERE DriveID = @DriveID
                        )
                        ORDER BY s.FullName";

                    SqlDataAdapter da = new SqlDataAdapter(query, con);
                    da.SelectCommand.Parameters.AddWithValue("@Department", userDepartment);
                    da.SelectCommand.Parameters.AddWithValue("@Search", txtSearch.Text.Trim());
                    da.SelectCommand.Parameters.AddWithValue("@DriveID", hfDriveID.Value);
                    da.Fill(dt);
                }

                gvStudents.DataSource = dt;
                gvStudents.DataBind();

                // Update student count
                if (studentCount != null)
                {
                    studentCount.InnerText = dt.Rows.Count + " students available";
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error searching: " + ex.Message, false);
            }
        }

        protected void btnClear_Click(object sender, EventArgs e)
        {
            txtSearch.Text = "";
            LoadStudents();
        }

        protected void btnApply_Click(object sender, EventArgs e)
        {
            int appliedCount = 0;

            try
            {
                using (SqlConnection con = new SqlConnection(conStr))
                {
                    con.Open();

                    foreach (GridViewRow row in gvStudents.Rows)
                    {
                        CheckBox chkSelect = (CheckBox)row.FindControl("chkSelect");
                        if (chkSelect != null && chkSelect.Checked)
                        {
                            int studentId = Convert.ToInt32(gvStudents.DataKeys[row.RowIndex].Value);

                            string query = @"INSERT INTO tbl_DriveApplications 
                                           (DriveID, StudentID, ApplicationDate, Status) 
                                           VALUES (@DriveID, @StudentID, GETDATE(), 'Applied')";

                            SqlCommand cmd = new SqlCommand(query, con);
                            cmd.Parameters.AddWithValue("@DriveID", hfDriveID.Value);
                            cmd.Parameters.AddWithValue("@StudentID", studentId);
                            cmd.ExecuteNonQuery();

                            appliedCount++;
                        }
                    }
                }

                if (appliedCount > 0)
                {
                    ShowMessage(appliedCount + " student(s) applied successfully!", true);
                    LoadStudents(); // Refresh the list
                }
                else
                {
                    ShowMessage("No students selected.", false);
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error applying students: " + ex.Message, false);
            }
        }

        protected void btnBack_Click(object sender, EventArgs e)
        {
            Response.Redirect("DepartmentDashboard.aspx");
        }

        private void ShowMessage(string message, bool isSuccess)
        {
            lblMessage.Text = message;
            pnlMessage.Visible = true;
            if (isSuccess)
            {
                pnlMessage.CssClass = "message-panel message-success";
            }
            else
            {
                pnlMessage.CssClass = "message-panel message-error";
            }
        }
    }
}