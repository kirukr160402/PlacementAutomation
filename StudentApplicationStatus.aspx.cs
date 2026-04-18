using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Placement_Automation
{
    public partial class StudentApplicationStatus : System.Web.UI.Page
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
                LoadStatus();
            }
        }

        private void LoadStatus()
        {
            try
            {
                string username = Session["UserName"].ToString();

                using (SqlConnection con = new SqlConnection(conStr))
                {
                    // First, get StudentID using username
                    string getStudentQuery = @"
                        SELECT StudentID FROM tbl_Students s
                        INNER JOIN tbl_User u ON u.Username = s.Roll_No OR u.Username = s.Register_No
                        WHERE u.Username = @Username";

                    SqlCommand getStudentCmd = new SqlCommand(getStudentQuery, con);
                    getStudentCmd.Parameters.AddWithValue("@Username", username);
                    con.Open();
                    object studentIdObj = getStudentCmd.ExecuteScalar();
                    con.Close();

                    if (studentIdObj == null)
                    {
                        ShowMessage("Student record not found. Please contact your department coordinator.", true);
                        return;
                    }

                    string studentId = studentIdObj.ToString();
                    Session["StudentID"] = studentId;

                    // Get drives applied by student
                    string drivesQuery = @"
                        SELECT 
                            d.DriveId,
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
                            END as Status,
                            po.OfferLetterPath
                        FROM tbl_Drive d
                        INNER JOIN tbl_DriveApplications da ON d.DriveId = da.DriveID
                        LEFT JOIN tbl_PlacementOffers po ON d.DriveId = po.DriveID AND po.StudentID = @StudentID
                        WHERE da.StudentID = @StudentID
                        ORDER BY d.Date DESC";

                    SqlCommand drivesCmd = new SqlCommand(drivesQuery, con);
                    drivesCmd.Parameters.AddWithValue("@StudentID", studentId);
                    SqlDataAdapter da = new SqlDataAdapter(drivesCmd);
                    DataTable dtDrives = new DataTable();
                    da.Fill(dtDrives);

                    gvDrives.DataSource = dtDrives;
                    gvDrives.DataBind();

                    // Calculate statistics
                    int totalApplied = dtDrives.Rows.Count;
                    int selected = 0;
                    int placed = 0;

                    foreach (DataRow row in dtDrives.Rows)
                    {
                        string status = row["Status"].ToString();
                        if (status == "Selected")
                            selected++;
                        else if (status == "Placed")
                            placed++;
                    }

                    lblTotalApplied.Text = totalApplied.ToString();
                    lblSelected.Text = selected.ToString();
                    lblPlaced.Text = placed.ToString();

                    // Get round-wise selections
                    string roundsQuery = @"
                        SELECT 
                            d.Company_Name,
                            rs.RoundName,
                            CONVERT(VARCHAR, rs.SelectionDate, 106) as SelectionDate,
                            CASE 
                                WHEN po.OfferID IS NOT NULL THEN 'Placed'
                                ELSE 'Selected'
                            END as Status
                        FROM tbl_RoundSelections rs
                        INNER JOIN tbl_Drive d ON rs.DriveID = d.DriveId
                        LEFT JOIN tbl_PlacementOffers po ON rs.DriveID = po.DriveID AND rs.StudentID = po.StudentID
                        WHERE rs.StudentID = @StudentID AND rs.IsSelected = 1
                        ORDER BY d.Company_Name, rs.SelectionDate DESC";

                    SqlCommand roundsCmd = new SqlCommand(roundsQuery, con);
                    roundsCmd.Parameters.AddWithValue("@StudentID", studentId);
                    SqlDataAdapter daRounds = new SqlDataAdapter(roundsCmd);
                    DataTable dtRounds = new DataTable();
                    daRounds.Fill(dtRounds);

                    gvRounds.DataSource = dtRounds;
                    gvRounds.DataBind();
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading status: " + ex.Message, true);
            }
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
            LoadStatus();
        }

        protected void gvRounds_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvRounds.PageIndex = e.NewPageIndex;
            LoadStatus();
        }

        private void ShowMessage(string message, bool isError)
        {
            lblMessage.Text = message;
            pnlMessage.Visible = true;
            pnlMessage.CssClass = isError ? "msg error" : "msg success";
        }
    }
}