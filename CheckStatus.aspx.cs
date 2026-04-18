using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI.WebControls;
using System.Text;

namespace Placement_Automation
{
    public partial class CheckStatus : System.Web.UI.Page
    {
        private string connectionString = ConfigurationManager.ConnectionStrings["PlacementConnectionString"].ConnectionString;
        private int? CurrentDriveId
        {
            get { return ViewState["CurrentDriveId"] as int?; }
            set { ViewState["CurrentDriveId"] = value; }
        }

        private string CurrentRoundName
        {
            get { return ViewState["CurrentRoundName"] as string; }
            set { ViewState["CurrentRoundName"] = value; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadCompanies();
            }
        }

        private void LoadCompanies()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    // First check if there are any drives
                    string checkQuery = "SELECT COUNT(*) FROM tbl_Drive";
                    SqlCommand checkCmd = new SqlCommand(checkQuery, conn);
                    conn.Open();
                    int driveCount = (int)checkCmd.ExecuteScalar();
                    conn.Close();

                    if (driveCount == 0)
                    {
                        ddlCompany.Items.Clear();
                        ddlCompany.Items.Insert(0, new ListItem("-- No Drives Available --", ""));
                        ShowMessage("No drives found in the system. Please add drives first.");
                        return;
                    }

                    string query = @"SELECT DISTINCT c.CompanyId, c.Organisation 
                                   FROM tbl_Company c 
                                   INNER JOIN tbl_Drive d ON c.CompanyId = d.CompanyId
                                   ORDER BY c.Organisation";

                    SqlDataAdapter da = new SqlDataAdapter(query, conn);
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    ddlCompany.DataSource = dt;
                    ddlCompany.DataTextField = "Organisation";
                    ddlCompany.DataValueField = "CompanyId";
                    ddlCompany.DataBind();

                    ddlCompany.Items.Insert(0, new ListItem("-- Select Company --", ""));
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading companies: " + ex.Message);
            }
        }

        protected void ddlCompany_SelectedIndexChanged(object sender, EventArgs e)
        {
            if (!string.IsNullOrEmpty(ddlCompany.SelectedValue))
            {
                int companyId = Convert.ToInt32(ddlCompany.SelectedValue);
                LoadDrives(companyId);
            }
            else
            {
                ddlDrive.Items.Clear();
                ddlDrive.Items.Insert(0, new ListItem("-- Select Drive --", ""));
                pnlDriveInfo.Visible = false;
                pnlDepartmentFilter.Visible = false;
                pnlSummary.Visible = false;
            }
        }

        private void LoadDrives(int companyId)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = @"SELECT DriveId, 
                                   CONVERT(VARCHAR, Date, 106) + ' - ' + Location AS DriveInfo
                                   FROM tbl_Drive 
                                   WHERE CompanyId = @CompanyId 
                                   ORDER BY Date DESC";

                    SqlCommand cmd = new SqlCommand(query, conn);
                    cmd.Parameters.AddWithValue("@CompanyId", companyId);

                    SqlDataAdapter da = new SqlDataAdapter(cmd);
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    ddlDrive.DataSource = dt;
                    ddlDrive.DataTextField = "DriveInfo";
                    ddlDrive.DataValueField = "DriveId";
                    ddlDrive.DataBind();

                    ddlDrive.Items.Insert(0, new ListItem("-- Select Drive --", ""));
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading drives: " + ex.Message);
            }
        }

        protected void ddlDrive_SelectedIndexChanged(object sender, EventArgs e)
        {
            if (!string.IsNullOrEmpty(ddlDrive.SelectedValue))
            {
                int driveId = Convert.ToInt32(ddlDrive.SelectedValue);
                CurrentDriveId = driveId;
                LoadDriveInfo(driveId);
                LoadDepartments(driveId);
                LoadRounds(driveId);
                pnlDepartmentFilter.Visible = true;
                pnlSummary.Visible = true;
            }
            else
            {
                pnlDriveInfo.Visible = false;
                pnlDepartmentFilter.Visible = false;
                pnlSummary.Visible = false;
            }
        }

        private void LoadDriveInfo(int driveId)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = @"SELECT c.Organisation as Company_Name, d.Location, d.Package, 
                                   d.Eligible_Department,
                                   (SELECT COUNT(*) FROM tbl_DriveApplications WHERE DriveID = d.DriveId) as TotalApplicants
                                   FROM tbl_Drive d
                                   INNER JOIN tbl_Company c ON d.CompanyId = c.CompanyId
                                   WHERE d.DriveId = @DriveId";

                    SqlCommand cmd = new SqlCommand(query, conn);
                    cmd.Parameters.AddWithValue("@DriveId", driveId);
                    conn.Open();

                    using (SqlDataReader reader = cmd.ExecuteReader())
                    {
                        if (reader.Read())
                        {
                            lblCompany.Text = reader["Company_Name"].ToString();
                            lblLocation.Text = reader["Location"].ToString();
                            lblPackage.Text = reader["Package"].ToString();
                            lblDepartments.Text = reader["Eligible_Department"].ToString();
                            lblTotalApplicants.Text = reader["TotalApplicants"].ToString();

                            pnlDriveInfo.Visible = true;
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading drive info: " + ex.Message);
            }
        }

        private void LoadDepartments(int driveId)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = @"SELECT DISTINCT s.Department 
                                   FROM tbl_Students s
                                   INNER JOIN tbl_DriveApplications da ON s.StudentId = da.StudentID
                                   WHERE da.DriveID = @DriveId
                                   ORDER BY s.Department";

                    SqlCommand cmd = new SqlCommand(query, conn);
                    cmd.Parameters.AddWithValue("@DriveId", driveId);

                    SqlDataAdapter da = new SqlDataAdapter(cmd);
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    ddlDepartment.DataSource = dt;
                    ddlDepartment.DataTextField = "Department";
                    ddlDepartment.DataValueField = "Department";
                    ddlDepartment.DataBind();

                    ddlDepartment.Items.Insert(0, new ListItem("All Departments", ""));
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading departments: " + ex.Message);
            }
        }

        private void LoadRounds(int driveId)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    // First get total rounds
                    string totalRoundsQuery = "SELECT MAX(RoundOrder) FROM tbl_Rounds WHERE DriveId = @DriveId";
                    SqlCommand totalCmd = new SqlCommand(totalRoundsQuery, conn);
                    totalCmd.Parameters.AddWithValue("@DriveId", driveId);
                    conn.Open();
                    int totalRounds = totalCmd.ExecuteScalar() != DBNull.Value ? Convert.ToInt32(totalCmd.ExecuteScalar()) : 0;
                    conn.Close();

                    string query = @"
                        SELECT 
                            r.RoundName, 
                            r.RoundOrder,
                            COUNT(CASE WHEN rs.IsSelected = 1 THEN 1 END) as SelectedCount,
                            COUNT(CASE WHEN po.OfferID IS NOT NULL THEN 1 END) as PlacedCount
                        FROM tbl_Rounds r
                        LEFT JOIN tbl_RoundSelections rs ON r.DriveId = rs.DriveID 
                            AND r.RoundName = rs.RoundName 
                            AND rs.IsSelected = 1
                        LEFT JOIN tbl_PlacementOffers po ON rs.DriveID = po.DriveID 
                            AND rs.StudentID = po.StudentID
                        WHERE r.DriveId = @DriveId
                        GROUP BY r.RoundName, r.RoundOrder
                        ORDER BY r.RoundOrder";

                    SqlCommand cmd = new SqlCommand(query, conn);
                    cmd.Parameters.AddWithValue("@DriveId", driveId);

                    SqlDataAdapter da = new SqlDataAdapter(cmd);
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    // Add a display text column
                    dt.Columns.Add("DisplayText", typeof(string));
                    foreach (DataRow row in dt.Rows)
                    {
                        string roundName = row["RoundName"].ToString();
                        int roundOrder = Convert.ToInt32(row["RoundOrder"]);
                        int selectedCount = Convert.ToInt32(row["SelectedCount"]);
                        int placedCount = Convert.ToInt32(row["PlacedCount"]);

                        if (roundOrder == totalRounds && placedCount > 0)
                        {
                            row["DisplayText"] = roundName + " ✓ (" + placedCount + " Placed)";
                        }
                        else if (selectedCount > 0)
                        {
                            row["DisplayText"] = roundName + " (" + selectedCount + " Selected)";
                        }
                        else
                        {
                            row["DisplayText"] = roundName;
                        }
                    }

                    rptRoundTabs.DataSource = dt;
                    rptRoundTabs.DataBind();

                    if (dt.Rows.Count > 0)
                    {
                        CurrentRoundName = dt.Rows[0]["RoundName"].ToString();
                        LoadStudents(driveId, CurrentRoundName, "");
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading rounds: " + ex.Message);
            }
        }

        protected string GetTabClass(string roundName)
        {
            if (CurrentRoundName == roundName)
                return "round-tab active";
            return "round-tab";
        }

        protected void rptRoundTabs_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "SelectRound")
            {
                string roundName = e.CommandArgument.ToString();
                CurrentRoundName = roundName;

                if (CurrentDriveId.HasValue)
                {
                    string department = ddlDepartment.SelectedValue;
                    LoadStudents(CurrentDriveId.Value, roundName, department);
                }

                // Rebind tabs to update active class
                LoadRounds(CurrentDriveId.Value);
            }
        }

        protected void ddlDepartment_SelectedIndexChanged(object sender, EventArgs e)
        {
            if (CurrentDriveId.HasValue && !string.IsNullOrEmpty(CurrentRoundName))
            {
                string department = ddlDepartment.SelectedValue;
                LoadStudents(CurrentDriveId.Value, CurrentRoundName, department);
            }
        }

        private void LoadStudents(int driveId, string roundName, string department)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    // First get total rounds to identify final round
                    string totalRoundsQuery = "SELECT MAX(RoundOrder) FROM tbl_Rounds WHERE DriveId = @DriveId";
                    SqlCommand totalCmd = new SqlCommand(totalRoundsQuery, conn);
                    totalCmd.Parameters.AddWithValue("@DriveId", driveId);
                    conn.Open();
                    int totalRounds = totalCmd.ExecuteScalar() != DBNull.Value ? Convert.ToInt32(totalCmd.ExecuteScalar()) : 0;
                    conn.Close();

                    // Get current round order
                    string currentRoundOrderQuery = "SELECT RoundOrder FROM tbl_Rounds WHERE DriveId = @DriveId AND RoundName = @RoundName";
                    SqlCommand orderCmd = new SqlCommand(currentRoundOrderQuery, conn);
                    orderCmd.Parameters.AddWithValue("@DriveId", driveId);
                    orderCmd.Parameters.AddWithValue("@RoundName", roundName);
                    conn.Open();
                    int currentRoundOrder = orderCmd.ExecuteScalar() != DBNull.Value ? Convert.ToInt32(orderCmd.ExecuteScalar()) : 0;
                    conn.Close();

                    string query = @"
                        SELECT 
                            s.StudentId,
                            s.FullName as StudentName,
                            s.Department,
                            s.Year as Semester,
                            s.CGPA,
                            CASE 
                                WHEN po.OfferID IS NOT NULL THEN 'Placed'
                                WHEN @IsFinalRound = 1 AND rs.IsSelected = 1 THEN 'Selected'
                                WHEN @IsFinalRound = 1 AND rs.IsSelected = 0 THEN 'Not Selected'
                                WHEN rs.IsSelected = 1 THEN 'Selected'
                                WHEN rs.IsSelected = 0 THEN 'Not Selected'
                                ELSE 'Not Started'
                            END as Status,
                            po.OfferLetterPath
                        FROM tbl_Students s
                        INNER JOIN tbl_DriveApplications da ON s.StudentId = da.StudentID
                        LEFT JOIN tbl_RoundSelections rs ON rs.StudentID = s.StudentId 
                            AND rs.DriveID = da.DriveID 
                            AND rs.RoundName = @RoundName
                        LEFT JOIN tbl_PlacementOffers po ON po.StudentID = s.StudentId 
                            AND po.DriveID = da.DriveID
                        WHERE da.DriveID = @DriveId";

                    if (!string.IsNullOrEmpty(department))
                    {
                        query += " AND s.Department = @Department";
                    }

                    query += " ORDER BY s.Department, s.Year, s.FullName";

                    SqlCommand cmd = new SqlCommand(query, conn);
                    cmd.Parameters.AddWithValue("@DriveId", driveId);
                    cmd.Parameters.AddWithValue("@RoundName", roundName);
                    cmd.Parameters.AddWithValue("@IsFinalRound", (currentRoundOrder == totalRounds && totalRounds > 0) ? 1 : 0);

                    if (!string.IsNullOrEmpty(department))
                    {
                        cmd.Parameters.AddWithValue("@Department", department);
                    }

                    SqlDataAdapter da = new SqlDataAdapter(cmd);
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    gvStudents.DataSource = dt;
                    gvStudents.DataBind();

                    // Update summary counts
                    UpdateSummaryCounts(dt);
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading students: " + ex.Message);
            }
        }

        private void UpdateSummaryCounts(DataTable dt)
        {
            int total = dt.Rows.Count;
            int placed = 0;
            int selected = 0;

            foreach (DataRow row in dt.Rows)
            {
                string status = row["Status"].ToString();
                if (status == "Placed")
                    placed++;
                else if (status == "Selected")
                    selected++;
            }

            // Update using JavaScript
            string script = "<script>" +
                "document.getElementById('totalCount').innerHTML = '" + total + "';" +
                "document.getElementById('placedCount').innerHTML = '" + placed + "';" +
                "document.getElementById('selectedCount').innerHTML = '" + selected + "';" +
                "</script>";
            ClientScript.RegisterStartupScript(this.GetType(), "UpdateCounts", script);
        }

        protected string GetStatusClass(string status)
        {
            switch (status)
            {
                case "Placed":
                    return "status-badge status-placed";
                case "Selected":
                    return "status-badge status-selected";
                case "Not Selected":
                    return "status-badge status-rejected";
                default:
                    return "status-badge status-pending";
            }
        }

        protected void btnExport_Click(object sender, EventArgs e)
        {
            if (CurrentDriveId.HasValue && !string.IsNullOrEmpty(CurrentRoundName))
            {
                ExportToExcel(CurrentDriveId.Value, CurrentRoundName, ddlDepartment.SelectedValue);
            }
        }

        private void ExportToExcel(int driveId, string roundName, string department)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    // Get total rounds to identify final round
                    string totalRoundsQuery = "SELECT MAX(RoundOrder) FROM tbl_Rounds WHERE DriveId = @DriveId";
                    SqlCommand totalCmd = new SqlCommand(totalRoundsQuery, conn);
                    totalCmd.Parameters.AddWithValue("@DriveId", driveId);
                    conn.Open();
                    int totalRounds = totalCmd.ExecuteScalar() != DBNull.Value ? Convert.ToInt32(totalCmd.ExecuteScalar()) : 0;
                    conn.Close();

                    // Get current round order
                    string currentRoundOrderQuery = "SELECT RoundOrder FROM tbl_Rounds WHERE DriveId = @DriveId AND RoundName = @RoundName";
                    SqlCommand orderCmd = new SqlCommand(currentRoundOrderQuery, conn);
                    orderCmd.Parameters.AddWithValue("@DriveId", driveId);
                    orderCmd.Parameters.AddWithValue("@RoundName", roundName);
                    conn.Open();
                    int currentRoundOrder = orderCmd.ExecuteScalar() != DBNull.Value ? Convert.ToInt32(orderCmd.ExecuteScalar()) : 0;
                    conn.Close();

                    string query = @"
                        SELECT 
                            s.FullName as 'Student Name',
                            s.Department,
                            s.Year as 'Semester',
                            s.CGPA,
                            CASE 
                                WHEN po.OfferID IS NOT NULL THEN 'Placed'
                                WHEN @IsFinalRound = 1 AND rs.IsSelected = 1 THEN 'Selected'
                                WHEN @IsFinalRound = 1 AND rs.IsSelected = 0 THEN 'Not Selected'
                                WHEN rs.IsSelected = 1 THEN 'Selected'
                                WHEN rs.IsSelected = 0 THEN 'Not Selected'
                                ELSE 'Not Started'
                            END as 'Status',
                            rs.SelectionDate as 'Selection Date',
                            po.OfferLetterPath as 'Offer Letter'
                        FROM tbl_Students s
                        INNER JOIN tbl_DriveApplications da ON s.StudentId = da.StudentID
                        LEFT JOIN tbl_RoundSelections rs ON rs.StudentID = s.StudentId 
                            AND rs.DriveID = da.DriveID 
                            AND rs.RoundName = @RoundName
                        LEFT JOIN tbl_PlacementOffers po ON po.StudentID = s.StudentId 
                            AND po.DriveID = da.DriveID
                        WHERE da.DriveID = @DriveId";

                    if (!string.IsNullOrEmpty(department))
                    {
                        query += " AND s.Department = @Department";
                    }

                    query += " ORDER BY s.Department, s.Year, s.FullName";

                    SqlCommand cmd = new SqlCommand(query, conn);
                    cmd.Parameters.AddWithValue("@DriveId", driveId);
                    cmd.Parameters.AddWithValue("@RoundName", roundName);
                    cmd.Parameters.AddWithValue("@IsFinalRound", (currentRoundOrder == totalRounds && totalRounds > 0) ? 1 : 0);

                    if (!string.IsNullOrEmpty(department))
                    {
                        cmd.Parameters.AddWithValue("@Department", department);
                    }

                    SqlDataAdapter da = new SqlDataAdapter(cmd);
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    // Export to Excel
                    Response.Clear();
                    Response.Buffer = true;
                    Response.AddHeader("content-disposition", "attachment;filename=SelectionStatus_" + DateTime.Now.ToString("yyyyMMdd_HHmmss") + ".xls");
                    Response.Charset = "";
                    Response.ContentType = "application/vnd.ms-excel";

                    StringBuilder sb = new StringBuilder();

                    // Add title
                    sb.Append("<h2>Selection Status Report</h2>");
                    sb.Append("<h3>Drive: " + lblCompany.Text + " - " + roundName + "</h3>");
                    sb.Append("<h3>Generated on: " + DateTime.Now.ToString("dd-MMM-yyyy HH:mm") + "</h3>");
                    sb.Append("<br/>");

                    sb.Append("<table border='1' cellpadding='5' cellspacing='0'>");
                    sb.Append("+展开");
                    foreach (DataColumn col in dt.Columns)
                    {
                        sb.Append("<th><b>" + col.ColumnName + "</b></th>");
                    }
                    sb.Append("</tr>");

                    foreach (DataRow row in dt.Rows)
                    {
                        sb.Append("+展开");
                        foreach (DataColumn col in dt.Columns)
                        {
                            string cellValue = row[col].ToString();
                            sb.Append("<td>" + cellValue + "</td>");
                        }
                        sb.Append("</tr>");
                    }
                    sb.Append("</table>");

                    Response.Output.Write(sb.ToString());
                    Response.Flush();
                    Response.End();
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error exporting to Excel: " + ex.Message);
            }
        }

        private void ShowMessage(string message)
        {
            lblMessage.Text = message;
            pnlMessage.Visible = true;

            // Auto-hide after 5 seconds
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