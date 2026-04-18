using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Web.UI.HtmlControls;
using System.Collections.Generic;

namespace Placement_Automation
{
    public partial class Dashboard : System.Web.UI.Page
    {
        private string connectionString ="";
        private string userDepartment = string.Empty;

        protected void Page_Load(object sender, EventArgs e)
        {
            try
            {
                // Get connection string
                if (System.Configuration.ConfigurationManager.ConnectionStrings["PlacementConnectionString"] != null)
                {
                    connectionString = System.Configuration.ConfigurationManager.ConnectionStrings["PlacementConnectionString"].ConnectionString;
                }

                // Check if user is logged in
                if (Session["UserId"] == null)
                {
                    Response.Redirect("Login.aspx");
                    return;
                }

                // Check if user is Placement Coordinator (UserRole = 1 or 3)
                if (Session["UserRole"] != null && Convert.ToInt32(Session["UserRole"]) != 1 && Convert.ToInt32(Session["UserRole"]) != 3)
                {
                    Response.Redirect("Unauthorized.aspx");
                    return;
                }

                // Get department from session if available
                if (Session["CoordinatorDepartment"] != null)
                {
                    userDepartment = Session["CoordinatorDepartment"].ToString();
                }

                if (!IsPostBack)
                {
                    // Set user information
                    SetUserInformation();

                    // Set current date
                    SetCurrentDate();

                    // Load all dashboard data
                    LoadDashboardData();
                    LoadGenderStatistics();
                    LoadDynamicYearData(); // Dynamic year data loading
                    LoadDepartmentStats();
                    LoadRecentPlacements();
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading page: " + ex.Message, "error");
            }
        }

        private void SetUserInformation()
        {
            try
            {
                string fullName = "Coordinator";
                if (Session["FullName"] != null)
                {
                    fullName = Session["FullName"].ToString();
                }

                lblCoordinatorName.Text = fullName;
                lblSidebarName.Text = fullName;
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Error setting user info: " + ex.Message);
            }
        }

        private void SetCurrentDate()
        {
            try
            {
                lblCurrentDate.Text = DateTime.Now.ToString("dddd, dd MMMM yyyy");
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Error setting date: " + ex.Message);
            }
        }

        private void LoadDashboardData()
        {
            try
            {
                if (string.IsNullOrEmpty(connectionString))
                {
                    ShowMessage("Database connection is not configured.", "error");
                    return;
                }

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();

                    // Get total students
                    string queryTotalStudents = "SELECT ISNULL(COUNT(*), 0) FROM tbl_Students";
                    using (SqlCommand cmd = new SqlCommand(queryTotalStudents, conn))
                    {
                        object result = cmd.ExecuteScalar();
                        lblTotalStudents.Text = (result != null && result != DBNull.Value) ? result.ToString() : "0";
                    }

                    // Get total placed students - using NoOfOffers column
                    string queryTotalPlaced = @"
                        SELECT ISNULL(COUNT(*), 0) 
                        FROM tbl_Students 
                        WHERE NoOfOffers > 0";

                    using (SqlCommand cmd = new SqlCommand(queryTotalPlaced, conn))
                    {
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

                    // Get total companies - using tbl_Company
                    try
                    {
                        string queryTotalCompanies = "SELECT ISNULL(COUNT(*), 0) FROM tbl_Company";
                        using (SqlCommand cmd = new SqlCommand(queryTotalCompanies, conn))
                        {
                            object result = cmd.ExecuteScalar();
                            lblTotalCompanies.Text = (result != null && result != DBNull.Value) ? result.ToString() : "0";
                        }
                    }
                    catch
                    {
                        lblTotalCompanies.Text = "0";
                    }

                    // Get active drives - using tbl_Drive
                    try
                    {
                        string queryActiveDrives = "SELECT ISNULL(COUNT(*), 0) FROM tbl_Drive WHERE Date >= GETDATE()";
                        using (SqlCommand cmd = new SqlCommand(queryActiveDrives, conn))
                        {
                            object result = cmd.ExecuteScalar();
                            lblActiveDrives.Text = (result != null && result != DBNull.Value) ? result.ToString() : "0";
                        }
                    }
                    catch
                    {
                        lblActiveDrives.Text = "0";
                    }
                }
            }
            catch (SqlException ex)
            {
                ShowMessage("Database error: " + ex.Message, "error");
                SetDefaultDashboardValues();
                System.Diagnostics.Debug.WriteLine("SQL Error: " + ex.ToString());
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading statistics: " + ex.Message, "error");
                SetDefaultDashboardValues();
                System.Diagnostics.Debug.WriteLine("General Error: " + ex.ToString());
            }
        }

        private void SetDefaultDashboardValues()
        {
            lblTotalStudents.Text = "0";
            lblTotalPlaced.Text = "0";
            lblPlacementRate.Text = "0%";
            lblTotalCompanies.Text = "0";
            lblActiveDrives.Text = "0";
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

                    // Get male students count
                    string queryMale = "SELECT ISNULL(COUNT(*), 0) FROM tbl_Students WHERE Gender = 'Male'";
                    using (SqlCommand cmd = new SqlCommand(queryMale, conn))
                    {
                        object result = cmd.ExecuteScalar();
                        lblMaleCount.Text = (result != null && result != DBNull.Value) ? result.ToString() : "0";
                    }

                    // Get female students count
                    string queryFemale = "SELECT ISNULL(COUNT(*), 0) FROM tbl_Students WHERE Gender = 'Female'";
                    using (SqlCommand cmd = new SqlCommand(queryFemale, conn))
                    {
                        object result = cmd.ExecuteScalar();
                        lblFemaleCount.Text = (result != null && result != DBNull.Value) ? result.ToString() : "0";
                    }

                    // Get placed male students - using NoOfOffers column
                    string queryMalePlaced = @"
                        SELECT ISNULL(COUNT(*), 0)
                        FROM tbl_Students 
                        WHERE Gender = 'Male' AND NoOfOffers > 0";

                    using (SqlCommand cmd = new SqlCommand(queryMalePlaced, conn))
                    {
                        object result = cmd.ExecuteScalar();
                        lblMalePlaced.Text = (result != null && result != DBNull.Value) ? result.ToString() : "0";
                    }

                    // Get placed female students - using NoOfOffers column
                    string queryFemalePlaced = @"
                        SELECT ISNULL(COUNT(*), 0)
                        FROM tbl_Students 
                        WHERE Gender = 'Female' AND NoOfOffers > 0";

                    using (SqlCommand cmd = new SqlCommand(queryFemalePlaced, conn))
                    {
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
                ShowMessage("Error loading gender statistics: " + ex.Message, "error");
                System.Diagnostics.Debug.WriteLine("Error in LoadGenderStatistics: " + ex.ToString());
            }
        }

        // NEW: Dynamically extract years from Batch field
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

        private void LoadDynamicYearData()
        {
            try
            {
                if (string.IsNullOrEmpty(connectionString))
                    return;

                // Get year statistics directly from database
                Dictionary<int, YearStats> yearStats = GetYearStatisticsFromDatabase();

                // Populate the dropdown with available years
                PopulateYearDropdown(yearStats);

                // Get selected range from dropdown
                string selectedRange = ddlYearRange.SelectedValue;
                Dictionary<int, YearStats> filteredStats = FilterYearStats(yearStats, selectedRange);

                // Generate year cards
                GenerateYearCards(filteredStats);
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading year-wise data: " + ex.Message, "error");
                System.Diagnostics.Debug.WriteLine("Error in LoadDynamicYearData: " + ex.ToString());
            }
        }

        private Dictionary<int, YearStats> GetYearStatisticsFromDatabase()
        {
            Dictionary<int, YearStats> stats = new Dictionary<int, YearStats>();

            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                conn.Open();

                // Get all students with their batch information
                string query = @"
                    SELECT 
                        Batch,
                        NoOfOffers
                    FROM tbl_Students 
                    WHERE Batch IS NOT NULL AND Batch != ''";

                using (SqlCommand cmd = new SqlCommand(query, conn))
                {
                    using (SqlDataReader reader = cmd.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            string batch = reader["Batch"].ToString();
                            int noOfOffers = SafeConvertToInt(reader["NoOfOffers"].ToString());

                            int year = ExtractYearFromBatch(batch);
                            if (year > 0)
                            {
                                if (!stats.ContainsKey(year))
                                {
                                    YearStats newStat = new YearStats();
                                    newStat.Year = year;
                                    newStat.TotalStudents = 0;
                                    newStat.PlacedStudents = 0;
                                    stats[year] = newStat;
                                }

                                stats[year].TotalStudents++;

                                if (noOfOffers > 0)
                                {
                                    stats[year].PlacedStudents++;
                                }
                            }
                        }
                    }
                }
            }

            // Calculate placement rates
            foreach (KeyValuePair<int, YearStats> kvp in stats)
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

        private void PopulateYearDropdown(Dictionary<int, YearStats> yearStats)
        {
            if (ddlYearRange.Items.Count <= 6) // Only populate if not already populated
            {
                // Get distinct years and sort
                List<int> years = new List<int>(yearStats.Keys);
                years.Sort();
                years.Reverse();

                // Clear existing items except the first few static ones
                while (ddlYearRange.Items.Count > 6)
                {
                    ddlYearRange.Items.RemoveAt(6);
                }

                // Add dynamic year ranges
                if (years.Count > 0)
                {
                    // Add all years option
                    ddlYearRange.Items.Insert(5, new ListItem("All Years (" + years.Count + " batches)", "all_years"));

                    // Add individual year options
                    foreach (int year in years)
                    {
                        ListItem yearItem = new ListItem(year + " Batch Only", "year_" + year);
                        ddlYearRange.Items.Add(yearItem);
                    }
                }
            }
        }

        private Dictionary<int, YearStats> FilterYearStats(Dictionary<int, YearStats> allStats, string range)
        {
            Dictionary<int, YearStats> filteredStats = new Dictionary<int, YearStats>();

            if (range == "all" || range == "all_years")
            {
                // Return all years
                filteredStats = new Dictionary<int, YearStats>(allStats);
            }
            else if (range == "custom")
            {
                // Show last 4 years
                List<int> sortedYears = new List<int>(allStats.Keys);
                sortedYears.Sort();
                sortedYears.Reverse();

                int count = 0;
                foreach (int year in sortedYears)
                {
                    if (count < 4)
                    {
                        filteredStats[year] = allStats[year];
                        count++;
                    }
                    else
                    {
                        break;
                    }
                }
            }
            else if (range.StartsWith("year_"))
            {
                // Show specific year
                string yearStr = range.Substring(5);
                int year = int.Parse(yearStr);
                if (allStats.ContainsKey(year))
                {
                    filteredStats[year] = allStats[year];
                }
            }
            else
            {
                // Handle numeric ranges (1, 2, 3, 4)
                int numberOfYears = int.Parse(range);
                List<int> sortedYears = new List<int>(allStats.Keys);
                sortedYears.Sort();
                sortedYears.Reverse();

                int count = 0;
                foreach (int year in sortedYears)
                {
                    if (count < numberOfYears)
                    {
                        filteredStats[year] = allStats[year];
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

        private void GenerateYearCards(Dictionary<int, YearStats> yearStats)
        {
            phYearCards.Controls.Clear();

            if (yearStats.Count == 0)
            {
                // Show no data message
                HtmlGenericControl noDataDiv = new HtmlGenericControl("div");
                noDataDiv.Attributes["class"] = "no-data";
                noDataDiv.InnerText = "No placement data available for the selected years.";
                noDataDiv.Style.Add("text-align", "center");
                noDataDiv.Style.Add("padding", "40px");
                noDataDiv.Style.Add("color", "#666");
                phYearCards.Controls.Add(noDataDiv);
                return;
            }

            // Create year grid container
            HtmlGenericControl yearGrid = new HtmlGenericControl("div");
            yearGrid.Attributes["class"] = "year-grid";

            // Sort years in descending order
            List<int> sortedYears = new List<int>(yearStats.Keys);
            sortedYears.Sort();
            sortedYears.Reverse();

            foreach (int year in sortedYears)
            {
                YearStats yearStat = yearStats[year];

                // Create year card
                HtmlGenericControl yearCard = new HtmlGenericControl("div");
                yearCard.Attributes["class"] = "year-card";

                // Year
                HtmlGenericControl yearDiv = new HtmlGenericControl("div");
                yearDiv.Attributes["class"] = "year";
                yearDiv.InnerText = yearStat.Year + " Batch";
                yearCard.Controls.Add(yearDiv);

                // Total students
                HtmlGenericControl totalDiv = new HtmlGenericControl("div");
                totalDiv.Attributes["class"] = "total";
                totalDiv.InnerText = yearStat.TotalStudents.ToString();
                yearCard.Controls.Add(totalDiv);

                // Stats container
                HtmlGenericControl statsDiv = new HtmlGenericControl("div");
                statsDiv.Attributes["style"] = "display: flex; justify-content: space-between; margin-top: 10px;";

                // Placed
                HtmlGenericControl placedSpan = new HtmlGenericControl("span");
                placedSpan.InnerText = "Placed: " + yearStat.PlacedStudents;
                statsDiv.Controls.Add(placedSpan);

                // Rate
                HtmlGenericControl rateSpan = new HtmlGenericControl("span");
                rateSpan.InnerText = yearStat.PlacementRate.ToString("F1") + "%";
                statsDiv.Controls.Add(rateSpan);

                yearCard.Controls.Add(statsDiv);

                // Add progress bar for visual representation
                HtmlGenericControl progressBar = new HtmlGenericControl("div");
                progressBar.Attributes["class"] = "progress-bar";
                progressBar.Style.Add("margin-top", "15px");
                progressBar.Style.Add("height", "6px");

                HtmlGenericControl progressFill = new HtmlGenericControl("div");
                progressFill.Attributes["class"] = "progress-fill";
                progressFill.Style.Add("width", yearStat.PlacementRate.ToString("F0") + "%");
                progressFill.Style.Add("height", "100%");
                progressFill.Style.Add("background", "linear-gradient(90deg, #1976d2, #64b5f6)");
                progressFill.Style.Add("border-radius", "10px");

                progressBar.Controls.Add(progressFill);
                yearCard.Controls.Add(progressBar);

                yearGrid.Controls.Add(yearCard);
            }

            phYearCards.Controls.Add(yearGrid);
        }

        // Event handler for year range change
        protected void ddlYearRange_SelectedIndexChanged(object sender, EventArgs e)
        {
            LoadDynamicYearData();
        }

        private void LoadDepartmentStats()
        {
            try
            {
                if (string.IsNullOrEmpty(connectionString))
                    return;

                DataTable dt = new DataTable();

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = @"
                        SELECT 
                            ISNULL(Department, 'Unknown') AS Department,
                            COUNT(*) AS TotalStudents,
                            SUM(CASE WHEN NoOfOffers > 0 THEN 1 ELSE 0 END) AS Placed,
                            CASE 
                                WHEN COUNT(*) > 0 
                                THEN (SUM(CASE WHEN NoOfOffers > 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*))
                                ELSE 0 
                            END AS PlacementRate
                        FROM tbl_Students
                        GROUP BY Department
                        HAVING COUNT(*) > 0
                        ORDER BY Department";

                    using (SqlDataAdapter da = new SqlDataAdapter(query, conn))
                    {
                        da.Fill(dt);
                    }
                }

                // Create a new DataTable for display with formatted columns
                DataTable displayDt = new DataTable();
                displayDt.Columns.Add("Department", typeof(string));
                displayDt.Columns.Add("Total Students", typeof(string));
                displayDt.Columns.Add("Placed", typeof(string));
                displayDt.Columns.Add("Placement Rate", typeof(string));

                // Copy and format the data
                foreach (DataRow row in dt.Rows)
                {
                    DataRow newRow = displayDt.NewRow();
                    newRow["Department"] = row["Department"].ToString();
                    newRow["Total Students"] = row["TotalStudents"].ToString();
                    newRow["Placed"] = row["Placed"].ToString();

                    double rate = Convert.ToDouble(row["PlacementRate"]);
                    newRow["Placement Rate"] = rate.ToString("F1") + "%";

                    displayDt.Rows.Add(newRow);
                }

                gvDeptStats.DataSource = displayDt;
                gvDeptStats.DataBind();
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading department statistics: " + ex.Message, "error");
                System.Diagnostics.Debug.WriteLine("Error in LoadDepartmentStats: " + ex.ToString());
            }
        }

        private void LoadRecentPlacements()
        {
            try
            {
                DataTable dt = new DataTable();

                using (SqlConnection con = new SqlConnection(connectionString))
                {
                    // Using NoOfOffers to identify placed students
                    string query = @"
                        SELECT TOP 10
                            FullName,
                            Register_No as RegisterNo,
                            Department,
                            'Placed' as Status,
                            CGPA,
                            NoOfOffers as Offers
                        FROM tbl_Students
                        WHERE NoOfOffers > 0
                        ORDER BY CreatedDate DESC";

                    SqlDataAdapter da = new SqlDataAdapter(query, con);
                    da.Fill(dt);
                }

                gvRecentPlacements.DataSource = dt;
                gvRecentPlacements.DataBind();
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading recent placements: " + ex.Message, "error");
                System.Diagnostics.Debug.WriteLine("Error in LoadRecentPlacements: " + ex.ToString());
            }
        }

        private int SafeConvertToInt(string value)
        {
            if (string.IsNullOrEmpty(value))
                return 0;

            int result = 0;
            int.TryParse(value, out result);
            return result;
        }

        private void ShowMessage(string message, string type)
        {
            try
            {
                pnlMessage.Visible = true;
                lblMessage.Text = message;

                if (type == "success")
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

        // Navigation methods for quick actions
        protected void btnTraining_Click(object sender, EventArgs e)
        {
            Response.Redirect("AddTraining.aspx");
        }

        protected void btnAddDrive_Click(object sender, EventArgs e)
        {
            Response.Redirect("AddDrive.aspx");
        }

        protected void btnManageOffers_Click(object sender, EventArgs e)
        {
            Response.Redirect("AddOffer.aspx");
        }

        protected void btnAddCompany_Click(object sender, EventArgs e)
        {
            Response.Redirect("AddCompany.aspx");
        }

        protected void btnReports_Click(object sender, EventArgs e)
        {
            Response.Redirect("Reports.aspx");
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();
            Response.Redirect("Login.aspx");
        }

        protected void btnSidebarAddUser_Click(object sender, EventArgs e)
        {
            Response.Redirect("AddUser.aspx");
        }
    }

    // Helper class for year statistics
    public class YearStats
    {
        public int Year { get; set; }
        public int TotalStudents { get; set; }
        public int PlacedStudents { get; set; }
        public double PlacementRate { get; set; }
    }
}