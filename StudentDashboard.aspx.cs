using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Text;

namespace Placement_Automation
{
    public partial class StudentDashboard : System.Web.UI.Page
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
                LoadStudentInfo();
                LoadStatistics();
                LoadDrivesData();
                LoadRoundWiseData();
            }
        }

        private void LoadStudentInfo()
        {
            if (Session["UserName"] != null)
            {
                lblStudentName.Text = Session["UserName"].ToString();
            }
        }

        private void LoadStatistics()
        {
            try
            {
                string studentId = GetStudentId();

                if (!string.IsNullOrEmpty(studentId))
                {
                    using (SqlConnection con = new SqlConnection(conStr))
                    {
                        con.Open();

                        // Total Applications
                        string query1 = "SELECT COUNT(*) FROM tbl_DriveApplications WHERE StudentID = @StudentID";
                        SqlCommand cmd1 = new SqlCommand(query1, con);
                        cmd1.Parameters.AddWithValue("@StudentID", studentId);
                        int totalApps = Convert.ToInt32(cmd1.ExecuteScalar());
                        lblApplicationsCount.Text = totalApps.ToString();

                        // Shortlisted (Selected in any round)
                        string query2 = @"SELECT COUNT(DISTINCT DriveID) 
                                         FROM tbl_RoundSelections 
                                         WHERE StudentID = @StudentID AND IsSelected = 1";
                        SqlCommand cmd2 = new SqlCommand(query2, con);
                        cmd2.Parameters.AddWithValue("@StudentID", studentId);
                        int shortlisted = Convert.ToInt32(cmd2.ExecuteScalar());
                        lblShortlistedCount.Text = shortlisted.ToString();

                        // Selected (Selected in final round)
                        string query3 = @"
                            SELECT COUNT(DISTINCT rs.DriveID)
                            FROM tbl_RoundSelections rs
                            INNER JOIN tbl_Rounds r ON rs.DriveID = r.DriveId AND rs.RoundName = r.RoundName
                            WHERE rs.StudentID = @StudentID 
                              AND rs.IsSelected = 1
                              AND r.RoundOrder = (SELECT MAX(RoundOrder) FROM tbl_Rounds WHERE DriveId = rs.DriveID)";
                        SqlCommand cmd3 = new SqlCommand(query3, con);
                        cmd3.Parameters.AddWithValue("@StudentID", studentId);
                        int selected = Convert.ToInt32(cmd3.ExecuteScalar());
                        lblSelectedCount.Text = selected.ToString();

                        // Placed (Has offer letter)
                        string query4 = @"SELECT COUNT(*) 
                                         FROM tbl_PlacementOffers 
                                         WHERE StudentID = @StudentID";
                        SqlCommand cmd4 = new SqlCommand(query4, con);
                        cmd4.Parameters.AddWithValue("@StudentID", studentId);
                        int placed = Convert.ToInt32(cmd4.ExecuteScalar());
                        lblPlacedCount.Text = placed.ToString();

                        con.Close();
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Error loading statistics: " + ex.Message);
            }
        }

        private void LoadDrivesData()
        {
            try
            {
                string studentId = GetStudentId();

                if (!string.IsNullOrEmpty(studentId))
                {
                    using (SqlConnection con = new SqlConnection(conStr))
                    {
                        string query = @"
                            SELECT 
                                d.Company_Name,
                                CONVERT(VARCHAR, d.Date, 106) as Date,
                                d.Location,
                                d.Package,
                                CASE 
                                    WHEN po.OfferID IS NOT NULL THEN 'Placed'
                                    WHEN EXISTS (SELECT 1 FROM tbl_RoundSelections rs2 
                                                WHERE rs2.DriveID = d.DriveId 
                                                  AND rs2.StudentID = @StudentID 
                                                  AND rs2.IsSelected = 1
                                                  AND rs2.RoundName = (SELECT RoundName FROM tbl_Rounds WHERE DriveId = d.DriveId AND RoundOrder = (SELECT MAX(RoundOrder) FROM tbl_Rounds WHERE DriveId = d.DriveId)))
                                    THEN 'Selected'
                                    WHEN EXISTS (SELECT 1 FROM tbl_RoundSelections rs2 
                                                WHERE rs2.DriveID = d.DriveId 
                                                  AND rs2.StudentID = @StudentID 
                                                  AND rs2.IsSelected = 1)
                                    THEN 'Shortlisted'
                                    ELSE 'Applied'
                                END as Status
                            FROM tbl_Drive d
                            INNER JOIN tbl_DriveApplications da ON d.DriveId = da.DriveID
                            LEFT JOIN tbl_PlacementOffers po ON d.DriveId = po.DriveID AND po.StudentID = @StudentID
                            WHERE da.StudentID = @StudentID
                            ORDER BY d.Date DESC";

                        SqlCommand cmd = new SqlCommand(query, con);
                        cmd.Parameters.AddWithValue("@StudentID", studentId);

                        SqlDataAdapter da = new SqlDataAdapter(cmd);
                        DataTable dt = new DataTable();
                        da.Fill(dt);

                        gvDrives.DataSource = dt;
                        gvDrives.DataBind();
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Error loading drives: " + ex.Message);
            }
        }

        private void LoadRoundWiseData()
        {
            try
            {
                string studentId = GetStudentId();

                if (!string.IsNullOrEmpty(studentId))
                {
                    using (SqlConnection con = new SqlConnection(conStr))
                    {
                        string query = @"
                            SELECT 
                                r.RoundName,
                                CASE WHEN rs.IsSelected = 1 THEN 1 ELSE 0 END as IsSelected
                            FROM tbl_Rounds r
                            CROSS JOIN (SELECT @StudentID as StudentID) s
                            LEFT JOIN tbl_RoundSelections rs ON r.DriveId = rs.DriveID 
                                AND rs.RoundName = r.RoundName 
                                AND rs.StudentID = @StudentID
                            WHERE r.DriveId = (SELECT TOP 1 DriveID FROM tbl_DriveApplications WHERE StudentID = @StudentID)
                            ORDER BY r.RoundOrder";

                        SqlCommand cmd = new SqlCommand(query, con);
                        cmd.Parameters.AddWithValue("@StudentID", studentId);

                        SqlDataAdapter da = new SqlDataAdapter(cmd);
                        DataTable dt = new DataTable();
                        da.Fill(dt);

                        StringBuilder labels = new StringBuilder();
                        StringBuilder data = new StringBuilder();

                        foreach (DataRow row in dt.Rows)
                        {
                            if (labels.Length > 0) labels.Append(",");
                            if (data.Length > 0) data.Append(",");

                            labels.Append(row["RoundName"].ToString());
                            data.Append(row["IsSelected"].ToString());
                        }

                        hfRoundsLabels.Value = labels.ToString();
                        hfRoundsData.Value = data.ToString();
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Error loading round data: " + ex.Message);
            }
        }

        private string GetStudentId()
        {
            // First check if StudentID is in session
            if (Session["StudentID"] != null && !string.IsNullOrEmpty(Session["StudentID"].ToString()))
            {
                return Session["StudentID"].ToString();
            }

            // If not, try to get from username
            string username = Session["UserName"].ToString();

            using (SqlConnection con = new SqlConnection(conStr))
            {
                string query = @"
                    SELECT StudentID FROM tbl_Students s
                    INNER JOIN tbl_User u ON u.Username = s.Roll_No OR u.Username = s.Register_No
                    WHERE u.Username = @Username";

                SqlCommand cmd = new SqlCommand(query, con);
                cmd.Parameters.AddWithValue("@Username", username);

                con.Open();
                object result = cmd.ExecuteScalar();
                con.Close();

                if (result != null)
                {
                    string studentId = result.ToString();
                    Session["StudentID"] = studentId;
                    return studentId;
                }
            }

            return "";
        }

        protected string GetStatusClass(string status)
        {
            switch (status)
            {
                case "Placed":
                    return "status-badge status-placed";
                case "Selected":
                    return "status-badge status-selected";
                case "Shortlisted":
                    return "status-badge status-selected";
                default:
                    return "status-badge status-pending";
            }
        }

        protected void gvDrives_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvDrives.PageIndex = e.NewPageIndex;
            LoadDrivesData();
        }
    }
}