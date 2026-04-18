using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Web.UI.HtmlControls;
using System.Collections.Generic;

namespace Placement_Automation
{
    public partial class DepartmentDashboard : System.Web.UI.Page
    {
        private string connectionString ="";
        private string userDepartment = string.Empty;
        private int coordinatorId = 0;

        protected void Page_Load(object sender, EventArgs e)
        {
            try
            {
                // Get connection string
                if (ConfigurationManager.ConnectionStrings["PlacementConnectionString"] != null)
                {
                    connectionString = ConfigurationManager.ConnectionStrings["PlacementConnectionString"].ConnectionString;
                }

                // Check if user is logged in
                if (Session["UserId"] == null)
                {
                    Response.Redirect("Login.aspx");
                    return;
                }

                coordinatorId = Convert.ToInt32(Session["UserId"]);

                if (!IsPostBack)
                {
                    // Load coordinator details
                    LoadCoordinatorDetails();

                    // Load all dashboard data
                    LoadStatistics();
                    LoadGenderStatistics();
                    LoadDynamicBatchData(); // Dynamic batch data loading
                    LoadAvailableDrives();
                    LoadAppliedDrives();
                    LoadTopPerformers();
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading page: " + ex.Message, false);
            }
        }

        private void LoadCoordinatorDetails()
        {
            try
            {
                if (string.IsNullOrEmpty(connectionString))
                {
                    ShowMessage("Database connection is not configured.", false);
                    return;
                }

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = "SELECT FullName, Department FROM tbl_User WHERE UserID = @UserID";

                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@UserID", coordinatorId);

                        conn.Open();
                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                string fullName = reader["FullName"].ToString();
                                userDepartment = reader["Department"].ToString();

                                // Set local page controls
                                lblCoordinatorName.Text = fullName;
                                lblDepartment.Text = userDepartment;
                                hfDepartment.Value = userDepartment;

                                // Set the sidebar labels
                                if (lblSidebarName != null)
                                    lblSidebarName.Text = fullName;

                                if (lblSidebarDept != null)
                                    lblSidebarDept.Text = userDepartment;

                                Session["CoordinatorDepartment"] = userDepartment;
                                Session["FullName"] = fullName;
                            }
                            else
                            {
                                Response.Redirect("Login.aspx");
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading coordinator details: " + ex.Message, false);
                System.Diagnostics.Debug.WriteLine("Error in LoadCoordinatorDetails: " + ex.Message);
            }
        }

        // ============ BUTTON CLICK HANDLERS ============

        protected void btnAddStudent_Click(object sender, EventArgs e)
        {
            Response.Redirect("AddStudent.aspx?Dept=" + Server.UrlEncode(userDepartment));
        }

        protected void btnEditStudent_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrEmpty(userDepartment) && Session["CoordinatorDepartment"] != null)
            {
                userDepartment = Session["CoordinatorDepartment"].ToString();
            }
            Response.Redirect("Admin.aspx?Dept=" + Server.UrlEncode(userDepartment));
        }

        protected void btnCheckStatus_Click(object sender, EventArgs e)
        {
            Response.Redirect("CheckStatus.aspx?Dept=" + Server.UrlEncode(userDepartment));
        }

        protected void btnUploadResume_Click(object sender, EventArgs e)
        {
            Response.Redirect("UploadResume.aspx?Dept=" + Server.UrlEncode(userDepartment));
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();
            Response.Redirect("Login.aspx");
        }

        protected void gvAvailableDrives_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "ApplyStudents")
            {
                int driveId = Convert.ToInt32(e.CommandArgument);
                Response.Redirect("ApplyStudents.aspx?DriveID=" + driveId + "&Dept=" + Server.UrlEncode(userDepartment));
            }
        }

        protected void btnAddUser_Click(object sender, EventArgs e)
        {
            Response.Redirect("AddStudentUser.aspx?Dept=" + Server.UrlEncode(userDepartment));
        }

        // ============ DYNAMIC BATCH STATISTICS METHODS ============

        // IMPORTANT: This is the event handler for the batch dropdown
        protected void ddlBatchRange_SelectedIndexChanged(object sender, EventArgs e)
        {
            LoadDynamicBatchData();
        }

        private void LoadDynamicBatchData()
        {
            try
            {
                if (string.IsNullOrEmpty(connectionString))
                    return;

                // Get batch statistics from database
                Dictionary<int, BatchStats> batchStats = GetBatchStatisticsFromDatabase();

                // Get selected range
                string selectedRange = ddlBatchRange.SelectedValue;
                Dictionary<int, BatchStats> filteredStats = FilterBatchStats(batchStats, selectedRange);

                // Generate batch cards
                GenerateBatchCards(filteredStats);
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading batch-wise data: " + ex.Message, false);
                System.Diagnostics.Debug.WriteLine("Error in LoadDynamicBatchData: " + ex.ToString());
            }
        }

        private int ExtractYearFromBatch(string batch)
        {
            if (string.IsNullOrEmpty(batch))
                return 0;

            // Try to find a 4-digit year in the batch string
            for (int i = 0; i <= batch.Length - 4; i++)
            {
                string possibleYear = batch.Substring(i, 4);
                int year;
                if (int.TryParse(possibleYear, out year))
                {
                    if (year >= 2000 && year <= 2030) // Valid year range
                    {
                        return year;
                    }
                }
            }
            return 0;
        }

        private Dictionary<int, BatchStats> GetBatchStatisticsFromDatabase()
        {
            Dictionary<int, BatchStats> stats = new Dictionary<int, BatchStats>();

            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                conn.Open();

                // Get all students in this department with their batch information
                string query = @"
                    SELECT 
                        Batch,
                        StudentId
                    FROM tbl_Students 
                    WHERE Department = @Department 
                    AND Batch IS NOT NULL 
                    AND Batch != ''";

                using (SqlCommand cmd = new SqlCommand(query, conn))
                {
                    cmd.Parameters.AddWithValue("@Department", userDepartment);

                    using (SqlDataReader reader = cmd.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            string batch = reader["Batch"].ToString();
                            int studentId = Convert.ToInt32(reader["StudentId"]);

                            int year = ExtractYearFromBatch(batch);
                            if (year > 0)
                            {
                                if (!stats.ContainsKey(year))
                                {
                                    BatchStats newStat = new BatchStats();
                                    newStat.Year = year;
                                    newStat.TotalStudents = 0;
                                    newStat.PlacedStudents = 0;
                                    stats[year] = newStat;
                                }

                                stats[year].TotalStudents++;
                                stats[year].StudentIds.Add(studentId);
                            }
                        }
                    }
                }

                // Get placed students count for each batch
                foreach (int year in new List<int>(stats.Keys))
                {
                    if (stats[year].StudentIds.Count > 0)
                    {
                        // Convert int list to string list for string.Join
                        List<string> studentIdStrings = new List<string>();
                        foreach (int id in stats[year].StudentIds)
                        {
                            studentIdStrings.Add(id.ToString());
                        }
                        string studentIdsList = string.Join(",", studentIdStrings.ToArray());

                        string placedQuery = @"
                            SELECT ISNULL(COUNT(DISTINCT StudentID), 0)
                            FROM tbl_Placements 
                            WHERE StudentID IN (" + studentIdsList + ")";

                        using (SqlCommand cmd = new SqlCommand(placedQuery, conn))
                        {
                            object result = cmd.ExecuteScalar();
                            stats[year].PlacedStudents = (result != null && result != DBNull.Value) ? Convert.ToInt32(result) : 0;
                        }
                    }
                }
            }

            // Calculate placement rates
            foreach (KeyValuePair<int, BatchStats> kvp in stats)
            {
                if (kvp.Value.TotalStudents > 0)
                {
                    kvp.Value.PlacementRate = (double)kvp.Value.PlacedStudents / kvp.Value.TotalStudents * 100;
                }
                else
                {
                    kvp.Value.PlacementRate = 0;
                }
            }

            return stats;
        }

        private Dictionary<int, BatchStats> FilterBatchStats(Dictionary<int, BatchStats> allStats, string range)
        {
            Dictionary<int, BatchStats> filteredStats = new Dictionary<int, BatchStats>();

            if (range == "all")
            {
                // Return all batches
                filteredStats = new Dictionary<int, BatchStats>(allStats);
            }
            else
            {
                int numberOfBatches = int.Parse(range);
                List<int> sortedBatches = new List<int>(allStats.Keys);
                sortedBatches.Sort();
                sortedBatches.Reverse();

                int count = 0;
                foreach (int batch in sortedBatches)
                {
                    if (count < numberOfBatches)
                    {
                        filteredStats[batch] = allStats[batch];
                        count++;
                    }
                    else
                    {
                        break;
                    }
                }
            }

            return filteredStats;
        }

        private void GenerateBatchCards(Dictionary<int, BatchStats> batchStats)
        {
            phBatchCards.Controls.Clear();

            if (batchStats.Count == 0)
            {
                // Show no data message
                HtmlGenericControl noDataDiv = new HtmlGenericControl("div");
                noDataDiv.Attributes["class"] = "no-data";
                noDataDiv.InnerText = "No batch data available for your department.";
                noDataDiv.Style.Add("text-align", "center");
                noDataDiv.Style.Add("padding", "40px");
                noDataDiv.Style.Add("color", "#666");
                phBatchCards.Controls.Add(noDataDiv);
                return;
            }

            // Create batch grid container
            HtmlGenericControl batchGrid = new HtmlGenericControl("div");
            batchGrid.Attributes["class"] = "year-grid";

            // Sort batches in descending order
            List<int> sortedBatches = new List<int>(batchStats.Keys);
            sortedBatches.Sort();
            sortedBatches.Reverse();

            foreach (int batch in sortedBatches)
            {
                BatchStats batchStat = batchStats[batch];

                // Create batch card
                HtmlGenericControl batchCard = new HtmlGenericControl("div");
                batchCard.Attributes["class"] = "year-card";

                // Batch Year
                HtmlGenericControl batchDiv = new HtmlGenericControl("div");
                batchDiv.Attributes["class"] = "year";
                batchDiv.InnerText = batchStat.Year + " Batch";
                batchCard.Controls.Add(batchDiv);

                // Total students
                HtmlGenericControl totalDiv = new HtmlGenericControl("div");
                totalDiv.Attributes["class"] = "total";
                totalDiv.InnerText = batchStat.TotalStudents.ToString();
                batchCard.Controls.Add(totalDiv);

                // Stats container
                HtmlGenericControl statsDiv = new HtmlGenericControl("div");
                statsDiv.Attributes["style"] = "display: flex; justify-content: space-between; margin-top: 10px;";

                // Placed
                HtmlGenericControl placedSpan = new HtmlGenericControl("span");
                placedSpan.InnerText = "Placed: " + batchStat.PlacedStudents;
                statsDiv.Controls.Add(placedSpan);

                // Rate
                HtmlGenericControl rateSpan = new HtmlGenericControl("span");
                rateSpan.InnerText = batchStat.PlacementRate.ToString("F1") + "%";
                statsDiv.Controls.Add(rateSpan);

                batchCard.Controls.Add(statsDiv);

                // Add progress bar for visual representation
                HtmlGenericControl progressBar = new HtmlGenericControl("div");
                progressBar.Attributes["class"] = "progress-bar";
                progressBar.Style.Add("margin-top", "15px");
                progressBar.Style.Add("height", "6px");

                HtmlGenericControl progressFill = new HtmlGenericControl("div");
                progressFill.Attributes["class"] = "progress-fill";
                progressFill.Style.Add("width", batchStat.PlacementRate.ToString("F0") + "%");
                progressFill.Style.Add("height", "100%");
                progressFill.Style.Add("background", "linear-gradient(90deg, #1976d2, #64b5f6)");
                progressFill.Style.Add("border-radius", "10px");

                progressBar.Controls.Add(progressFill);
                batchCard.Controls.Add(progressBar);

                batchGrid.Controls.Add(batchCard);
            }

            phBatchCards.Controls.Add(batchGrid);
        }

        // ============ DATA LOADING METHODS ============

        private void LoadStatistics()
        {
            try
            {
                if (string.IsNullOrEmpty(connectionString))
                    return;

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();

                    // Total Students
                    string queryTotal = "SELECT ISNULL(COUNT(*), 0) FROM tbl_Students WHERE Department = @Department";
                    using (SqlCommand cmd = new SqlCommand(queryTotal, conn))
                    {
                        cmd.Parameters.AddWithValue("@Department", userDepartment);
                        object result = cmd.ExecuteScalar();
                        lblTotalStudents.Text = (result != null && result != DBNull.Value) ? result.ToString() : "0";
                    }

                    // Placed Students - Count distinct students with placements
                    string queryPlaced = @"
                        SELECT ISNULL(COUNT(DISTINCT s.StudentId), 0)
                        FROM tbl_Students s
                        INNER JOIN tbl_Placements p ON s.StudentId = p.StudentID
                        WHERE s.Department = @Department";

                    using (SqlCommand cmd = new SqlCommand(queryPlaced, conn))
                    {
                        cmd.Parameters.AddWithValue("@Department", userDepartment);
                        object result = cmd.ExecuteScalar();
                        lblTotalPlaced.Text = (result != null && result != DBNull.Value) ? result.ToString() : "0";
                    }

                    // Calculate placement rate
                    int totalStudents = SafeConvertToInt(lblTotalStudents.Text);
                    int totalPlaced = SafeConvertToInt(lblTotalPlaced.Text);

                    if (totalStudents > 0)
                    {
                        double rate = (double)totalPlaced / totalStudents * 100;
                        lblPlacementRate.Text = rate.ToString("F1") + "%";
                    }
                    else
                    {
                        lblPlacementRate.Text = "0%";
                    }

                    // Active Drives - Using future dates only
                    string queryActiveDrives = @"
                        SELECT ISNULL(COUNT(*), 0)
                        FROM tbl_Drive 
                        WHERE Eligible_Department LIKE '%' + @Department + '%'
                        AND Date >= GETDATE()";

                    using (SqlCommand cmd = new SqlCommand(queryActiveDrives, conn))
                    {
                        cmd.Parameters.AddWithValue("@Department", userDepartment);
                        object result = cmd.ExecuteScalar();
                        lblActiveDrives.Text = (result != null && result != DBNull.Value) ? result.ToString() : "0";
                    }

                    // Total Applications
                    string queryApplications = @"
                        SELECT ISNULL(COUNT(*), 0)
                        FROM tbl_DriveApplications da
                        INNER JOIN tbl_Students s ON da.StudentID = s.StudentId
                        WHERE s.Department = @Department";

                    using (SqlCommand cmd = new SqlCommand(queryApplications, conn))
                    {
                        cmd.Parameters.AddWithValue("@Department", userDepartment);
                        object result = cmd.ExecuteScalar();
                        lblTotalApplications.Text = (result != null && result != DBNull.Value) ? result.ToString() : "0";
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading statistics: " + ex.Message, false);
                System.Diagnostics.Debug.WriteLine("Error in LoadStatistics: " + ex.Message);
            }
        }

        private void LoadGenderStatistics()
        {
            try
            {
                if (string.IsNullOrEmpty(connectionString))
                    return;

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();

                    // Male students count
                    string queryMale = "SELECT ISNULL(COUNT(*), 0) FROM tbl_Students WHERE Department = @Department AND Gender = 'Male'";
                    using (SqlCommand cmd = new SqlCommand(queryMale, conn))
                    {
                        cmd.Parameters.AddWithValue("@Department", userDepartment);
                        object result = cmd.ExecuteScalar();
                        lblMaleCount.Text = (result != null && result != DBNull.Value) ? result.ToString() : "0";
                    }

                    // Female students count
                    string queryFemale = "SELECT ISNULL(COUNT(*), 0) FROM tbl_Students WHERE Department = @Department AND Gender = 'Female'";
                    using (SqlCommand cmd = new SqlCommand(queryFemale, conn))
                    {
                        cmd.Parameters.AddWithValue("@Department", userDepartment);
                        object result = cmd.ExecuteScalar();
                        lblFemaleCount.Text = (result != null && result != DBNull.Value) ? result.ToString() : "0";
                    }

                    // Placed male students
                    string queryMalePlaced = @"
                        SELECT ISNULL(COUNT(DISTINCT s.StudentId), 0)
                        FROM tbl_Students s
                        INNER JOIN tbl_Placements p ON s.StudentId = p.StudentID
                        WHERE s.Department = @Department 
                        AND s.Gender = 'Male'";

                    using (SqlCommand cmd = new SqlCommand(queryMalePlaced, conn))
                    {
                        cmd.Parameters.AddWithValue("@Department", userDepartment);
                        object result = cmd.ExecuteScalar();
                        lblMalePlaced.Text = (result != null && result != DBNull.Value) ? result.ToString() : "0";
                    }

                    // Placed female students
                    string queryFemalePlaced = @"
                        SELECT ISNULL(COUNT(DISTINCT s.StudentId), 0)
                        FROM tbl_Students s
                        INNER JOIN tbl_Placements p ON s.StudentId = p.StudentID
                        WHERE s.Department = @Department 
                        AND s.Gender = 'Female'";

                    using (SqlCommand cmd = new SqlCommand(queryFemalePlaced, conn))
                    {
                        cmd.Parameters.AddWithValue("@Department", userDepartment);
                        object result = cmd.ExecuteScalar();
                        lblFemalePlaced.Text = (result != null && result != DBNull.Value) ? result.ToString() : "0";
                    }

                    // Calculate and set progress bars
                    int maleTotal = SafeConvertToInt(lblMaleCount.Text);
                    int malePlaced = SafeConvertToInt(lblMalePlaced.Text);
                    int femaleTotal = SafeConvertToInt(lblFemaleCount.Text);
                    int femalePlaced = SafeConvertToInt(lblFemalePlaced.Text);

                    if (maleTotal > 0)
                    {
                        double maleRate = (double)malePlaced / maleTotal * 100;
                        progressMale.Style["width"] = maleRate.ToString("F0") + "%";
                        lblMaleRate.Text = maleRate.ToString("F1") + "%";
                    }
                    else
                    {
                        progressMale.Style["width"] = "0%";
                        lblMaleRate.Text = "0%";
                    }

                    if (femaleTotal > 0)
                    {
                        double femaleRate = (double)femalePlaced / femaleTotal * 100;
                        progressFemale.Style["width"] = femaleRate.ToString("F0") + "%";
                        lblFemaleRate.Text = femaleRate.ToString("F1") + "%";
                    }
                    else
                    {
                        progressFemale.Style["width"] = "0%";
                        lblFemaleRate.Text = "0%";
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading gender statistics: " + ex.Message, false);
                System.Diagnostics.Debug.WriteLine("Error in LoadGenderStatistics: " + ex.Message);
            }
        }

        private void LoadAvailableDrives()
        {
            try
            {
                DataTable dt = new DataTable();

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = @"
                SELECT 
                    d.DriveId, 
                    d.Company_Name, 
                    d.Date, 
                    d.Location, 
                    d.Course, 
                    d.Gender, 
                    d.Package,
                    d.MinCGPA,
                    d.MinPercentage,
                    d.BacklogsAllowed,
                    d.PassoutYear,
                    d.JobDescriptionPath,
                    ISNULL((SELECT COUNT(*) FROM tbl_DriveApplications da 
                     WHERE da.DriveID = d.DriveId AND da.StudentID IN 
                     (SELECT StudentId FROM tbl_Students WHERE Department = @Department)), 0) as AppliedCount
                FROM tbl_Drive d
                WHERE d.Eligible_Department LIKE '%' + @Department + '%'
                AND d.Date >= GETDATE()
                ORDER BY d.Date ASC";

                    using (SqlDataAdapter da = new SqlDataAdapter(query, conn))
                    {
                        da.SelectCommand.Parameters.AddWithValue("@Department", userDepartment);
                        da.Fill(dt);
                    }
                }

                gvAvailableDrives.DataSource = dt;
                gvAvailableDrives.DataBind();
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading available drives: " + ex.Message, false);
                System.Diagnostics.Debug.WriteLine("Error in LoadAvailableDrives: " + ex.Message);
            }
        }

        private void LoadAppliedDrives()
        {
            try
            {
                DataTable dt = new DataTable();

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = @"
                SELECT TOP 10
                    d.Company_Name,
                    CONVERT(VARCHAR, d.Date, 106) as [Drive Date],
                    d.Location,
                    CONVERT(VARCHAR, da.ApplicationDate, 106) as [Applied On],
                    da.Status,
                    s.FullName as [Student Name],
                    s.Roll_No as [Roll No]
                FROM tbl_DriveApplications da
                INNER JOIN tbl_Drive d ON da.DriveID = d.DriveId
                INNER JOIN tbl_Students s ON da.StudentID = s.StudentId
                WHERE s.Department = @Department
                ORDER BY da.ApplicationDate DESC";

                    using (SqlDataAdapter da = new SqlDataAdapter(query, conn))
                    {
                        da.SelectCommand.Parameters.AddWithValue("@Department", userDepartment);
                        da.Fill(dt);
                    }
                }

                gvAppliedDrives.DataSource = dt;
                gvAppliedDrives.DataBind();
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Error in LoadAppliedDrives: " + ex.Message);
            }
        }

        private void LoadTopPerformers()
        {
            try
            {
                DataTable dt = new DataTable();

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = @"
                SELECT TOP 5
                    s.FullName as [Student Name],
                    s.Roll_No as [Roll No],
                    s.Batch as [Batch],
                    COUNT(p.PlacementID) as [Offers],
                    MAX(p.Package) as [Highest Package (LPA)]
                FROM tbl_Students s
                INNER JOIN tbl_Placements p ON s.StudentId = p.StudentID
                WHERE s.Department = @Department  -- ← ADD THIS!
                GROUP BY s.FullName, s.Roll_No, s.Batch
                ORDER BY COUNT(p.PlacementID) DESC, MAX(p.Package) DESC";

                    using (SqlDataAdapter da = new SqlDataAdapter(query, conn))
                    {
                        da.SelectCommand.Parameters.AddWithValue("@Department", userDepartment);  // ← CRITICAL!
                        da.Fill(dt);
                    }
                }

                gvTopPerformers.DataSource = dt;
                gvTopPerformers.DataBind();
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Error in LoadTopPerformers: " + ex.Message);
            }
        }
        // ============ HELPER METHODS ============

        private int SafeConvertToInt(string value)
        {
            if (string.IsNullOrEmpty(value))
                return 0;

            int result = 0;
            int.TryParse(value, out result);
            return result;
        }

        private void ShowMessage(string message, bool isSuccess)
        {
            try
            {
                pnlMessage.Visible = true;
                lblMessage.Text = message;

                if (isSuccess)
                {
                    pnlMessage.CssClass = "message-panel message-success";
                }
                else
                {
                    pnlMessage.CssClass = "message-panel message-error";
                }
            }
            catch
            {
                // Ignore message display errors
            }
        }
    }

    // Helper class for batch statistics
    public class BatchStats
    {
        public int Year { get; set; }
        public int TotalStudents { get; set; }
        public int PlacedStudents { get; set; }
        public double PlacementRate { get; set; }
        public List<int> StudentIds { get; set; }

        public BatchStats()
        {
            StudentIds = new List<int>();
        }
    }
}