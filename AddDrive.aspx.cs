using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;
using System.Text;
using System.Collections.Generic;
using System.Linq;
using System.IO;
using System.Configuration;

namespace Placement_Automation
{
    public partial class AddDrive : System.Web.UI.Page
    {
        private string connectionString = ConfigurationManager.ConnectionStrings["PlacementConnectionString"].ConnectionString;
        private string jobDescriptionFolder = "~/Uploads/JD/";

        // Store rounds in session
        private List<RoundDefinition> TempRounds
        {
            get
            {
                if (Session["TempRounds"] == null)
                    Session["TempRounds"] = new List<RoundDefinition>();
                return (List<RoundDefinition>)Session["TempRounds"];
            }
            set
            {
                Session["TempRounds"] = value;
            }
        }

        // Store current drive ID in session
        private int? CurrentDriveId
        {
            get { return Session["CurrentDriveId"] as int?; }
            set { Session["CurrentDriveId"] = value; }
        }

        // Store current round info
        private int CurrentRoundOrder
        {
            get
            {
                if (ViewState["CurrentRoundOrder"] == null)
                    return 1;
                return (int)ViewState["CurrentRoundOrder"];
            }
            set { ViewState["CurrentRoundOrder"] = value; }
        }

        private int CurrentRoundId
        {
            get
            {
                if (ViewState["CurrentRoundId"] == null)
                    return 0;
                return (int)ViewState["CurrentRoundId"];
            }
            set { ViewState["CurrentRoundId"] = value; }
        }

        private string CurrentRoundName
        {
            get
            {
                if (ViewState["CurrentRoundName"] == null)
                    return "";
                return ViewState["CurrentRoundName"].ToString();
            }
            set { ViewState["CurrentRoundName"] = value; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            // Create upload folder if it doesn't exist
            if (!Directory.Exists(Server.MapPath(jobDescriptionFolder)))
            {
                Directory.CreateDirectory(Server.MapPath(jobDescriptionFolder));
            }

            if (!IsPostBack)
            {
                // Load data for Add Drive tab
                LoadCompanies();
                LoadAllDrives();

                // Load data for Manage Selections tab
                LoadSelectCompanies();
                LoadSelectionHistory();
                LoadPlacementRecords();

                // Hide selection panels initially
                pnlRoundSelection.Visible = false;

                // Set initial tab
                hfActiveTab.Value = "add";
                hfStudentFilter.Value = "all";
            }
            else
            {
                // On postback, restore the active tab
                string activeTab = hfActiveTab.Value;
                if (!string.IsNullOrEmpty(activeTab))
                {
                    string script = "<script type='text/javascript'>switchTab('" + activeTab + "');</script>";
                    ClientScript.RegisterStartupScript(this.GetType(), "RestoreTab", script);
                }
            }
        }

        #region Add Drive Methods

        private void LoadCompanies()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = "SELECT CompanyId, Organisation, Industry FROM tbl_Company ORDER BY Organisation";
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
                ShowMessage("Error loading companies: " + ex.Message, true);
            }
        }

        protected void ddlCompany_SelectedIndexChanged(object sender, EventArgs e)
        {
            if (!string.IsNullOrEmpty(ddlCompany.SelectedValue))
            {
                int companyId = Convert.ToInt32(ddlCompany.SelectedValue);
                LoadCompanyDetails(companyId);
            }
            else
            {
                txtCompanyName.Text = "";
                txtSector.Text = "";
            }
        }

        private void LoadCompanyDetails(int companyId)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = "SELECT Organisation, Industry FROM tbl_Company WHERE CompanyId = @CompanyId";
                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@CompanyId", companyId);
                        conn.Open();
                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                txtCompanyName.Text = reader["Organisation"].ToString();
                                txtSector.Text = reader["Industry"].ToString();
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading company details: " + ex.Message, true);
            }
        }

        private void LoadAllDrives()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = @"SELECT d.DriveId, c.Organisation as Company_Name, d.Course, d.Gender, 
                                    CONVERT(VARCHAR, d.Date, 106) as Date, d.Location, 
                                    ISNULL(d.Selected, 0) as Selected, 
                                    ISNULL(d.Package, 0) as Package,
                                    (SELECT COUNT(*) FROM tbl_DriveApplications WHERE DriveID = d.DriveId) as Applicants
                            FROM tbl_Drive d
                            INNER JOIN tbl_Company c ON d.CompanyId = c.CompanyId
                            ORDER BY d.Date DESC";

                    SqlDataAdapter da = new SqlDataAdapter(query, conn);
                    DataTable dt = new DataTable();
                    da.Fill(dt);
                    gvAllDrives.DataSource = dt;
                    gvAllDrives.DataBind();
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading drives: " + ex.Message, true);
            }
        }

        protected void btnAddRound_Click(object sender, EventArgs e)
        {
            if (!string.IsNullOrEmpty(txtNewRound.Text) && txtNewRound.Text.Trim().Length > 0)
            {
                List<RoundDefinition> rounds = TempRounds;
                rounds.Add(new RoundDefinition
                {
                    TempId = Guid.NewGuid().ToString(),
                    RoundName = txtNewRound.Text.Trim(),
                    RoundOrder = rounds.Count + 1
                });
                TempRounds = rounds;
                txtNewRound.Text = "";
                BindRoundsRepeater();
            }
            else
            {
                ShowMessage("Please enter a round name", true);
            }
        }

        protected void rptRounds_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "RemoveRound")
            {
                string tempId = e.CommandArgument.ToString();
                List<RoundDefinition> rounds = TempRounds;
                rounds.RemoveAll(r => r.TempId == tempId);

                for (int i = 0; i < rounds.Count; i++)
                {
                    rounds[i].RoundOrder = i + 1;
                }

                TempRounds = rounds;
                BindRoundsRepeater();
            }
        }

        private void BindRoundsRepeater()
        {
            try
            {
                List<RoundDefinition> rounds = TempRounds.OrderBy(r => r.RoundOrder).ToList();
                rptRounds.DataSource = rounds;
                rptRounds.DataBind();
                pnlNoRounds.Visible = rounds.Count == 0;
            }
            catch (Exception ex)
            {
                ShowMessage("Error binding rounds: " + ex.Message, true);
            }
        }

        protected void btnSaveDrive_Click(object sender, EventArgs e)
        {
            // Trigger validation on the Save button click
            Page.Validate("AddDrive");

            if (Page.IsValid)
            {
                try
                {
                    if (ValidateAddDriveForm())
                    {
                        string jobDescriptionPath = UploadJobDescription();
                        int driveId = SaveDrive(jobDescriptionPath);
                        if (driveId > 0)
                        {
                            SaveRounds(driveId, GetRoundsData());
                            ShowMessage("Placement drive added successfully with " + TempRounds.Count + " rounds!", false);
                            ClearAddDriveForm();
                            LoadAllDrives();
                            LoadSelectCompanies();
                            LoadSelectionHistory();
                        }
                    }
                }
                catch (Exception ex)
                {
                    ShowMessage("Error: " + ex.Message, true);
                }
            }
        }

        private string UploadJobDescription()
        {
            if (fuJobDescription.HasFile)
            {
                try
                {
                    string fileName = Path.GetFileName(fuJobDescription.FileName);
                    string fileExtension = Path.GetExtension(fileName).ToLower();

                    if (fileExtension != ".pdf" && fileExtension != ".doc" && fileExtension != ".docx")
                    {
                        throw new Exception("Only PDF and DOC files are allowed");
                    }

                    if (fuJobDescription.PostedFile.ContentLength > 5 * 1024 * 1024)
                    {
                        throw new Exception("File size must be less than 5MB");
                    }

                    string uniqueFileName = Guid.NewGuid().ToString() + "_" + fileName;
                    string savePath = Server.MapPath(jobDescriptionFolder + uniqueFileName);
                    fuJobDescription.SaveAs(savePath);
                    return jobDescriptionFolder + uniqueFileName;
                }
                catch (Exception ex)
                {
                    throw new Exception("Error uploading file: " + ex.Message);
                }
            }
            return "";
        }

        private bool ValidateAddDriveForm()
        {
            // Additional validation beyond the validators
            if (string.IsNullOrEmpty(ddlCompany.SelectedValue))
            {
                ShowMessage("Please select a Company", true);
                return false;
            }
            if (string.IsNullOrEmpty(ddlCourse.SelectedValue))
            {
                ShowMessage("Please select Course", true);
                return false;
            }
            bool deptSelected = false;
            foreach (ListItem item in cblDepartments.Items)
            {
                if (item.Selected)
                {
                    deptSelected = true;
                    break;
                }
            }
            if (!deptSelected)
            {
                ShowMessage("Please select at least one Eligible Department", true);
                return false;
            }
            if (string.IsNullOrEmpty(ddlGender.SelectedValue))
            {
                ShowMessage("Please select Gender", true);
                return false;
            }
            if (string.IsNullOrEmpty(txtDate.Text))
            {
                ShowMessage("Please select Drive Date", true);
                return false;
            }
            if (string.IsNullOrEmpty(txtLocation.Text.Trim()))
            {
                ShowMessage("Please enter Location", true);
                return false;
            }
            decimal package;
            if (!decimal.TryParse(txtPackage.Text, out package) || package <= 0)
            {
                ShowMessage("Please enter a valid package amount", true);
                return false;
            }
            if (TempRounds.Count == 0)
            {
                ShowMessage("Please add at least one selection round", true);
                return false;
            }
            return true;
        }

        private string GetSelectedDepartments()
        {
            StringBuilder selectedDepts = new StringBuilder();
            foreach (ListItem item in cblDepartments.Items)
            {
                if (item.Selected)
                {
                    if (selectedDepts.Length > 0)
                        selectedDepts.Append(",");
                    selectedDepts.Append(item.Value);
                }
            }
            return selectedDepts.ToString();
        }

        private int SaveDrive(string jobDescriptionPath)
        {
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                conn.Open();
                int companyId = Convert.ToInt32(ddlCompany.SelectedValue);

                string query = @"INSERT INTO tbl_Drive 
                               (CompanyId, Company_Name, Sector, Course, Eligible_Department, Gender, Date, Location, Package, Selected, 
                                MinCGPA, MinPercentage, BacklogsAllowed, PassoutYear, JobDescriptionPath) 
                               OUTPUT INSERTED.DriveId
                               VALUES 
                               (@CompanyId, @Company_Name, @Sector, @Course, @Eligible_Department, @Gender, @Date, @Location, @Package, 0,
                                @MinCGPA, @MinPercentage, @BacklogsAllowed, @PassoutYear, @JobDescriptionPath)";

                using (SqlCommand cmd = new SqlCommand(query, conn))
                {
                    cmd.Parameters.AddWithValue("@CompanyId", companyId);
                    cmd.Parameters.AddWithValue("@Company_Name", txtCompanyName.Text.Trim());
                    cmd.Parameters.AddWithValue("@Sector", txtSector.Text.Trim());
                    cmd.Parameters.AddWithValue("@Course", ddlCourse.SelectedValue);
                    cmd.Parameters.AddWithValue("@Eligible_Department", GetSelectedDepartments());
                    cmd.Parameters.AddWithValue("@Gender", ddlGender.SelectedValue);
                    cmd.Parameters.AddWithValue("@Date", DateTime.Parse(txtDate.Text));
                    cmd.Parameters.AddWithValue("@Location", txtLocation.Text.Trim());
                    cmd.Parameters.AddWithValue("@Package", Convert.ToDecimal(txtPackage.Text));
                    cmd.Parameters.AddWithValue("@MinCGPA", string.IsNullOrEmpty(txtMinCGPA.Text) ? (object)DBNull.Value : Convert.ToDecimal(txtMinCGPA.Text));
                    cmd.Parameters.AddWithValue("@MinPercentage", string.IsNullOrEmpty(txtMinPercentage.Text) ? (object)DBNull.Value : Convert.ToInt32(txtMinPercentage.Text));
                    cmd.Parameters.AddWithValue("@BacklogsAllowed", string.IsNullOrEmpty(ddlBacklogsAllowed.SelectedValue) ? 99 : Convert.ToInt32(ddlBacklogsAllowed.SelectedValue));
                    cmd.Parameters.AddWithValue("@PassoutYear", string.IsNullOrEmpty(txtPassoutYear.Text) ? (object)DBNull.Value : txtPassoutYear.Text);
                    cmd.Parameters.AddWithValue("@JobDescriptionPath", string.IsNullOrEmpty(jobDescriptionPath) ? (object)DBNull.Value : jobDescriptionPath);
                    return (int)cmd.ExecuteScalar();
                }
            }
        }

        private void SaveRounds(int driveId, List<RoundData> rounds)
        {
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                conn.Open();
                for (int i = 0; i < rounds.Count; i++)
                {
                    string query = @"INSERT INTO tbl_Rounds (DriveId, RoundName, RoundOrder) 
                                   VALUES (@DriveId, @RoundName, @RoundOrder)";
                    using (SqlCommand cmd = new SqlCommand(query, conn))
                    {
                        cmd.Parameters.AddWithValue("@DriveId", driveId);
                        cmd.Parameters.AddWithValue("@RoundName", rounds[i].RoundName);
                        cmd.Parameters.AddWithValue("@RoundOrder", i + 1);
                        cmd.ExecuteNonQuery();
                    }
                }
            }
        }

        private List<RoundData> GetRoundsData()
        {
            List<RoundData> rounds = new List<RoundData>();
            foreach (RepeaterItem item in rptRounds.Items)
            {
                HiddenField hfTempId = (HiddenField)item.FindControl("hfTempRoundId");
                if (hfTempId != null)
                {
                    RoundDefinition roundItem = TempRounds.Find(r => r.TempId == hfTempId.Value);
                    if (roundItem != null)
                    {
                        rounds.Add(new RoundData { RoundName = roundItem.RoundName });
                    }
                }
            }
            return rounds;
        }

        protected void btnReset_Click(object sender, EventArgs e)
        {
            ClearAddDriveForm();
        }

        private void ClearAddDriveForm()
        {
            ddlCompany.SelectedIndex = 0;
            txtCompanyName.Text = "";
            txtSector.Text = "";
            txtPackage.Text = "";
            ddlCourse.SelectedIndex = 0;
            foreach (ListItem item in cblDepartments.Items)
                item.Selected = false;
            ddlGender.SelectedIndex = 0;
            txtDate.Text = "";
            txtLocation.Text = "";
            txtMinCGPA.Text = "";
            txtMinPercentage.Text = "";
            ddlBacklogsAllowed.SelectedIndex = 0;
            txtPassoutYear.Text = "";
            Session.Remove("TempRounds");
            TempRounds = new List<RoundDefinition>();
            BindRoundsRepeater();
            hfDriveId.Value = "0";
            btnSaveDrive.Text = "Add Drive";
        }

        protected void gvAllDrives_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvAllDrives.PageIndex = e.NewPageIndex;
            LoadAllDrives();
        }

        protected void gvAllDrives_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "EditDrive")
            {
                int driveId = Convert.ToInt32(e.CommandArgument);
                LoadDriveForEdit(driveId);
            }
            else if (e.CommandName == "DeleteDrive")
            {
                int driveId = Convert.ToInt32(e.CommandArgument);
                DeleteDrive(driveId);
            }
        }

        private void LoadDriveForEdit(int driveId)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = @"SELECT * FROM tbl_Drive WHERE DriveId = @DriveId";
                    SqlCommand cmd = new SqlCommand(query, conn);
                    cmd.Parameters.AddWithValue("@DriveId", driveId);
                    conn.Open();
                    SqlDataReader reader = cmd.ExecuteReader();

                    if (reader.Read())
                    {
                        ddlCompany.SelectedValue = reader["CompanyId"].ToString();
                        LoadCompanyDetails(Convert.ToInt32(reader["CompanyId"]));
                        txtPackage.Text = reader["Package"].ToString();
                        ddlCourse.SelectedValue = reader["Course"].ToString();
                        ddlGender.SelectedValue = reader["Gender"].ToString();
                        txtDate.Text = Convert.ToDateTime(reader["Date"]).ToString("dd-MMM-yyyy");
                        txtLocation.Text = reader["Location"].ToString();

                        string departments = reader["Eligible_Department"].ToString();
                        string[] deptArray = departments.Split(',');
                        foreach (ListItem item in cblDepartments.Items)
                        {
                            item.Selected = deptArray.Contains(item.Value);
                        }

                        txtMinCGPA.Text = reader["MinCGPA"] != DBNull.Value ? reader["MinCGPA"].ToString() : "";
                        txtMinPercentage.Text = reader["MinPercentage"] != DBNull.Value ? reader["MinPercentage"].ToString() : "";
                        ddlBacklogsAllowed.SelectedValue = reader["BacklogsAllowed"] != DBNull.Value ? reader["BacklogsAllowed"].ToString() : "0";
                        txtPassoutYear.Text = reader["PassoutYear"] != DBNull.Value ? reader["PassoutYear"].ToString() : "";

                        Session.Remove("TempRounds");
                        LoadRoundsForEdit(driveId);

                        hfDriveId.Value = driveId.ToString();
                        btnSaveDrive.Text = "Update Drive";

                        ShowMessage("Drive loaded for editing. Make changes and click 'Update Drive'", false);
                    }
                    conn.Close();
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading drive for edit: " + ex.Message, true);
            }
        }

        private void LoadRoundsForEdit(int driveId)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = "SELECT RoundId, RoundName, RoundOrder FROM tbl_Rounds WHERE DriveId = @DriveId ORDER BY RoundOrder";
                    SqlCommand cmd = new SqlCommand(query, conn);
                    cmd.Parameters.AddWithValue("@DriveId", driveId);
                    conn.Open();
                    SqlDataReader reader = cmd.ExecuteReader();

                    List<RoundDefinition> rounds = new List<RoundDefinition>();
                    while (reader.Read())
                    {
                        rounds.Add(new RoundDefinition
                        {
                            TempId = reader["RoundId"].ToString(),
                            RoundName = reader["RoundName"].ToString(),
                            RoundOrder = Convert.ToInt32(reader["RoundOrder"])
                        });
                    }
                    TempRounds = rounds;
                    BindRoundsRepeater();
                    conn.Close();
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading rounds: " + ex.Message, true);
            }
        }

        private void DeleteDrive(int driveId)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();

                    string deleteRounds = "DELETE FROM tbl_Rounds WHERE DriveId = @DriveId";
                    SqlCommand cmdRounds = new SqlCommand(deleteRounds, conn);
                    cmdRounds.Parameters.AddWithValue("@DriveId", driveId);
                    cmdRounds.ExecuteNonQuery();

                    string deleteApplications = "DELETE FROM tbl_DriveApplications WHERE DriveID = @DriveId";
                    SqlCommand cmdApps = new SqlCommand(deleteApplications, conn);
                    cmdApps.Parameters.AddWithValue("@DriveId", driveId);
                    cmdApps.ExecuteNonQuery();

                    string deleteSelections = "DELETE FROM tbl_RoundSelections WHERE DriveID = @DriveId";
                    SqlCommand cmdSelections = new SqlCommand(deleteSelections, conn);
                    cmdSelections.Parameters.AddWithValue("@DriveId", driveId);
                    cmdSelections.ExecuteNonQuery();

                    string deleteDrive = "DELETE FROM tbl_Drive WHERE DriveId = @DriveId";
                    SqlCommand cmdDrive = new SqlCommand(deleteDrive, conn);
                    cmdDrive.Parameters.AddWithValue("@DriveId", driveId);
                    int rowsAffected = cmdDrive.ExecuteNonQuery();

                    conn.Close();

                    if (rowsAffected > 0)
                    {
                        ShowMessage("Drive deleted successfully!", false);
                        LoadAllDrives();
                        LoadSelectCompanies();
                        LoadSelectionHistory();
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error deleting drive: " + ex.Message, true);
            }
        }

        #endregion

        #region Update Selection Methods

        private void LoadSelectCompanies()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = @"SELECT DISTINCT c.CompanyId, c.Organisation 
                                   FROM tbl_Company c 
                                   INNER JOIN tbl_Drive d ON c.CompanyId = d.CompanyId
                                   ORDER BY c.Organisation";

                    SqlDataAdapter da = new SqlDataAdapter(query, conn);
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    ddlSelectCompany.DataSource = dt;
                    ddlSelectCompany.DataTextField = "Organisation";
                    ddlSelectCompany.DataValueField = "CompanyId";
                    ddlSelectCompany.DataBind();
                    ddlSelectCompany.Items.Insert(0, new ListItem("-- Select Company --", ""));
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading companies: " + ex.Message, true);
            }
        }

        protected void ddlSelectCompany_SelectedIndexChanged(object sender, EventArgs e)
        {
            if (!string.IsNullOrEmpty(ddlSelectCompany.SelectedValue))
            {
                int companyId = Convert.ToInt32(ddlSelectCompany.SelectedValue);
                LoadDrivesForCompany(companyId);

                // Reset panel visibility
                pnlRoundSelection.Visible = false;
                pnlDriveInfo.Visible = false;

                // Clear any previous messages
                pnlMessage.Visible = false;
            }
            else
            {
                ddlSelectDrive.Items.Clear();
                ddlSelectDrive.Items.Insert(0, new ListItem("-- Select Drive --", ""));
                pnlDriveInfo.Visible = false;
                pnlRoundSelection.Visible = false;
            }
            hfActiveTab.Value = "update";
        }

        private void LoadDrivesForCompany(int companyId)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = @"SELECT DriveId, 
                                           CONVERT(VARCHAR, Date, 106) + ' - ' + Location AS DriveInfo,
                                           Date, Location, Company_Name
                                   FROM tbl_Drive 
                                   WHERE CompanyId = @CompanyId 
                                   ORDER BY Date DESC";

                    SqlCommand cmd = new SqlCommand(query, conn);
                    cmd.Parameters.AddWithValue("@CompanyId", companyId);
                    SqlDataAdapter da = new SqlDataAdapter(cmd);
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    ddlSelectDrive.DataSource = dt;
                    ddlSelectDrive.DataTextField = "DriveInfo";
                    ddlSelectDrive.DataValueField = "DriveId";
                    ddlSelectDrive.DataBind();
                    ddlSelectDrive.Items.Insert(0, new ListItem("-- Select Drive --", ""));

                    pnlDriveInfo.Visible = false;
                    pnlRoundSelection.Visible = false;
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading drives: " + ex.Message, true);
            }
        }

        protected void ddlSelectDrive_SelectedIndexChanged(object sender, EventArgs e)
{
    if (!string.IsNullOrEmpty(ddlSelectDrive.SelectedValue))
    {
        int driveId = Convert.ToInt32(ddlSelectDrive.SelectedValue);
        CurrentDriveId = driveId;
        
        // Reset round selection panel visibility
        pnlRoundSelection.Visible = true;
        
        LoadDriveForSelection(driveId);
        LoadRoundProgress();
        LoadRoundForSelection();
        LoadSelectedStudentsSummaryWithFilter();
        LoadRoundWiseSummary();
        LoadPlacementRecords();  // Add this line to refresh placement records
        
        // Reset filter to 'all' when changing drives
        hfStudentFilter.Value = "all";
    }
    else
    {
        pnlDriveInfo.Visible = false;
        pnlRoundSelection.Visible = false;
    }
    hfActiveTab.Value = "update";
}
        private void LoadDriveForSelection(int driveId)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string driveQuery = @"SELECT d.CompanyId, c.Organisation as Company_Name, d.Location, 
                                        d.Package
                                        FROM tbl_Drive d
                                        INNER JOIN tbl_Company c ON d.CompanyId = c.CompanyId
                                        WHERE d.DriveId = @DriveId";

                    SqlCommand cmd = new SqlCommand(driveQuery, conn);
                    cmd.Parameters.AddWithValue("@DriveId", driveId);
                    conn.Open();

                    using (SqlDataReader reader = cmd.ExecuteReader())
                    {
                        if (reader.Read())
                        {
                            if (ddlSelectCompany.Items.FindByValue(reader["CompanyId"].ToString()) != null)
                                ddlSelectCompany.SelectedValue = reader["CompanyId"].ToString();

                            lblDriveCompany.Text = reader["Company_Name"].ToString();
                            lblDriveLocation.Text = reader["Location"].ToString();
                            lblDrivePackage.Text = reader["Package"].ToString();
                            pnlDriveInfo.Visible = true;
                        }
                    }
                    conn.Close();
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading drive details: " + ex.Message, true);
            }
        }

        private void LoadRoundProgress()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();

                    // Get all rounds for this drive
                    string roundsQuery = "SELECT RoundId, RoundName, RoundOrder FROM tbl_Rounds WHERE DriveId = @DriveId ORDER BY RoundOrder";
                    SqlCommand roundsCmd = new SqlCommand(roundsQuery, conn);
                    roundsCmd.Parameters.AddWithValue("@DriveId", CurrentDriveId.Value);

                    SqlDataAdapter da = new SqlDataAdapter(roundsCmd);
                    DataTable dtRounds = new DataTable();
                    da.Fill(dtRounds);

                    // Get the last completed round order
                    string completedQuery = @"
                SELECT ISNULL(MAX(r.RoundOrder), 0) 
                FROM tbl_Rounds r
                WHERE r.DriveId = @DriveId 
                  AND EXISTS (SELECT 1 FROM tbl_RoundSelections rs 
                              WHERE rs.DriveID = r.DriveId 
                                AND rs.RoundName = r.RoundName 
                                AND rs.IsSelected = 1)";

                    SqlCommand completedCmd = new SqlCommand(completedQuery, conn);
                    completedCmd.Parameters.AddWithValue("@DriveId", CurrentDriveId.Value);
                    int lastCompletedRound = (int)completedCmd.ExecuteScalar();

                    conn.Close();

                    // Add status column
                    dtRounds.Columns.Add("Status", typeof(string));

                    foreach (DataRow row in dtRounds.Rows)
                    {
                        int roundOrder = Convert.ToInt32(row["RoundOrder"]);

                        if (roundOrder <= lastCompletedRound)
                        {
                            row["Status"] = "completed";
                        }
                        else if (roundOrder == lastCompletedRound + 1 && lastCompletedRound < dtRounds.Rows.Count)
                        {
                            row["Status"] = "active";
                        }
                        else
                        {
                            row["Status"] = "";
                        }
                    }

                    rptRoundProgress.DataSource = dtRounds;
                    rptRoundProgress.DataBind();
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading round progress: " + ex.Message, true);
            }
        }

        private void LoadRoundForSelection()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    // First, check if there are any applicants for this drive
                    string checkApplicantsQuery = "SELECT COUNT(*) FROM tbl_DriveApplications WHERE DriveID = @DriveId";
                    SqlCommand checkCmd = new SqlCommand(checkApplicantsQuery, conn);
                    checkCmd.Parameters.AddWithValue("@DriveId", CurrentDriveId.Value);
                    conn.Open();
                    int applicantCount = (int)checkCmd.ExecuteScalar();
                    conn.Close();

                    if (applicantCount == 0)
                    {
                        ShowMessage("No students have applied for this drive yet. Please ask students to apply first.", false);
                        gvStudentsForSelection.Visible = false;
                        btnSaveCurrentRound.Visible = false;
                        lblCurrentRound.Text = "No Applicants";
                        return;
                    }

                    // Get last completed round order
                    string completedQuery = @"
                SELECT ISNULL(MAX(r.RoundOrder), 0) 
                FROM tbl_Rounds r
                WHERE r.DriveId = @DriveId 
                  AND EXISTS (SELECT 1 FROM tbl_RoundSelections rs 
                              WHERE rs.DriveID = r.DriveId 
                                AND rs.RoundName = r.RoundName 
                                AND rs.IsSelected = 1)";

                    SqlCommand completedCmd = new SqlCommand(completedQuery, conn);
                    completedCmd.Parameters.AddWithValue("@DriveId", CurrentDriveId.Value);
                    conn.Open();
                    int lastCompletedRound = (int)completedCmd.ExecuteScalar();
                    conn.Close();

                    int totalRounds = GetTotalRounds();

                    // Check if all rounds are completed
                    if (lastCompletedRound >= totalRounds)
                    {
                        // All rounds completed - show message but keep panel visible
                        lblCurrentRound.Text = "All rounds completed!";
                        gvStudentsForSelection.Visible = false;
                        btnSaveCurrentRound.Visible = false;
                        btnPreviousRound.Visible = (totalRounds > 1);
                        btnNextRound.Visible = false;

                        // Show info message but don't hide the panel
                        ShowMessage("All rounds have been completed for this drive! " +
                                   GetSelectedCount() + " student(s) have been placed.", false);
                        return;
                    }

                    // Determine which round to load (next incomplete round)
                    int roundToLoad = lastCompletedRound + 1;

                    // Get the round to load
                    string nextRoundQuery = @"
                SELECT TOP 1 RoundId, RoundName, RoundOrder 
                FROM tbl_Rounds 
                WHERE DriveId = @DriveId 
                  AND RoundOrder = @RoundOrder
                ORDER BY RoundOrder";

                    SqlCommand nextRoundCmd = new SqlCommand(nextRoundQuery, conn);
                    nextRoundCmd.Parameters.AddWithValue("@DriveId", CurrentDriveId.Value);
                    nextRoundCmd.Parameters.AddWithValue("@RoundOrder", roundToLoad);
                    conn.Open();
                    SqlDataReader reader = nextRoundCmd.ExecuteReader();

                    if (reader.Read())
                    {
                        CurrentRoundId = Convert.ToInt32(reader["RoundId"]);
                        CurrentRoundName = reader["RoundName"].ToString();
                        CurrentRoundOrder = Convert.ToInt32(reader["RoundOrder"]);

                        hfCurrentRoundId.Value = CurrentRoundId.ToString();
                        hfCurrentRoundName.Value = CurrentRoundName;
                        hfCurrentRoundOrder.Value = CurrentRoundOrder.ToString();

                        lblCurrentRound.Text = CurrentRoundName;

                        reader.Close();

                        // Load students for this round
                        LoadStudentsForRound();

                        // Set navigation buttons visibility
                        btnPreviousRound.Visible = (CurrentRoundOrder > 1);

                        // Check if current round has selections
                        string checkRoundCompleted = @"
                    SELECT COUNT(*) FROM tbl_RoundSelections 
                    WHERE DriveID = @DriveId 
                      AND RoundName = @RoundName 
                      AND IsSelected = 1";

                        SqlCommand checkRoundCmd = new SqlCommand(checkRoundCompleted, conn);
                        checkRoundCmd.Parameters.AddWithValue("@DriveId", CurrentDriveId.Value);
                        checkRoundCmd.Parameters.AddWithValue("@RoundName", CurrentRoundName);
                        int selectedInCurrentRound = (int)checkRoundCmd.ExecuteScalar();

                        btnNextRound.Visible = (CurrentRoundOrder < totalRounds && selectedInCurrentRound > 0);
                        btnSaveCurrentRound.Visible = true;
                        gvStudentsForSelection.Visible = true;
                    }
                    else
                    {
                        reader.Close();
                        lblCurrentRound.Text = "No rounds configured";
                        gvStudentsForSelection.Visible = false;
                        btnSaveCurrentRound.Visible = false;
                        btnPreviousRound.Visible = false;
                        btnNextRound.Visible = false;
                    }

                    conn.Close();
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading round: " + ex.Message, true);
                System.Diagnostics.Debug.WriteLine("Error in LoadRoundForSelection: " + ex.ToString());
            }
        }

        // Helper method to get selected count for the drive
        private int GetSelectedCount()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = @"
                SELECT COUNT(DISTINCT StudentID) 
                FROM tbl_RoundSelections 
                WHERE DriveID = @DriveId AND IsSelected = 1";

                    SqlCommand cmd = new SqlCommand(query, conn);
                    cmd.Parameters.AddWithValue("@DriveId", CurrentDriveId.Value);

                    conn.Open();
                    int count = (int)cmd.ExecuteScalar();
                    conn.Close();

                    return count;
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Error getting selected count: " + ex.Message);
                return 0;
            }
        }
        private void LoadStudentsForRound()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    DataTable dt = new DataTable();

                    // First, check if there are any applicants for this drive
                    string checkApplicantsQuery = "SELECT COUNT(*) FROM tbl_DriveApplications WHERE DriveID = @DriveId";
                    SqlCommand checkCmd = new SqlCommand(checkApplicantsQuery, conn);
                    checkCmd.Parameters.AddWithValue("@DriveId", CurrentDriveId.Value);
                    conn.Open();
                    int applicantCount = (int)checkCmd.ExecuteScalar();
                    conn.Close();

                    if (applicantCount == 0)
                    {
                        ShowMessage("No students have applied for this drive yet. Please ask students to apply first.", false);
                        gvStudentsForSelection.Visible = false;
                        btnSaveCurrentRound.Visible = false;
                        return;
                    }

                    // IMPORTANT: For Round 1, show ALL applicants without checking previous selections
                    if (CurrentRoundOrder == 1)
                    {
                        // Round 1: Show ALL applicants who applied for this drive
                        string query = @"
                    SELECT 
                        s.StudentId,
                        s.Roll_No,
                        s.FullName as StudentName,
                        s.Department,
                        s.Year as Semester,
                        s.CGPA,
                        ISNULL(rs.IsSelected, 0) as IsSelected,
                        STUFF((SELECT ', ' + rs2.RoundName 
                               FROM tbl_RoundSelections rs2 
                               WHERE rs2.StudentID = s.StudentId 
                                 AND rs2.DriveID = @DriveId 
                                 AND rs2.IsSelected = 1
                               ORDER BY rs2.SelectionDate
                               FOR XML PATH('')), 1, 2, '') as PreviousSelections
                    FROM tbl_Students s
                    INNER JOIN tbl_DriveApplications da ON s.StudentId = da.StudentID
                    LEFT JOIN tbl_RoundSelections rs ON rs.StudentID = s.StudentId 
                        AND rs.DriveID = da.DriveID 
                        AND rs.RoundName = @RoundName
                    WHERE da.DriveID = @DriveId
                    ORDER BY s.Department, s.Year, s.FullName";

                        SqlCommand cmd = new SqlCommand(query, conn);
                        cmd.Parameters.AddWithValue("@DriveId", CurrentDriveId.Value);
                        cmd.Parameters.AddWithValue("@RoundName", CurrentRoundName);
                        conn.Open();
                        SqlDataAdapter da = new SqlDataAdapter(cmd);
                        da.Fill(dt);
                        conn.Close();

                        if (dt.Rows.Count > 0)
                        {
                            gvStudentsForSelection.DataSource = dt;
                            gvStudentsForSelection.DataBind();
                            gvStudentsForSelection.Visible = true;
                            btnSaveCurrentRound.Visible = true;
                            btnNextRound.Visible = false;
                            btnPreviousRound.Visible = false;

                            // Update selected count display
                            string script = "updateStudentCount();";
                            ClientScript.RegisterStartupScript(this.GetType(), "UpdateCount", script, true);
                        }
                        else
                        {
                            ShowMessage("No students have applied for this drive yet.", false);
                            gvStudentsForSelection.Visible = false;
                            btnSaveCurrentRound.Visible = false;
                        }
                    }
                    else
                    {
                        // For Round 2, 3, 4...: Show ONLY students who were selected in the previous round
                        string previousRoundName = GetPreviousRoundName();

                        if (string.IsNullOrEmpty(previousRoundName))
                        {
                            ShowMessage("Previous round not found. Please check the round configuration.", true);
                            gvStudentsForSelection.Visible = false;
                            btnSaveCurrentRound.Visible = false;
                            return;
                        }

                        // First check if any students were selected in the previous round
                        string checkSelectedQuery = @"
                    SELECT COUNT(*) FROM tbl_RoundSelections 
                    WHERE DriveID = @DriveId 
                      AND RoundName = @PreviousRoundName 
                      AND IsSelected = 1";

                        SqlCommand checkSelectedCmd = new SqlCommand(checkSelectedQuery, conn);
                        checkSelectedCmd.Parameters.AddWithValue("@DriveId", CurrentDriveId.Value);
                        checkSelectedCmd.Parameters.AddWithValue("@PreviousRoundName", previousRoundName);
                        conn.Open();
                        int selectedCount = (int)checkSelectedCmd.ExecuteScalar();
                        conn.Close();

                        if (selectedCount == 0)
                        {
                            ShowMessage("No students were selected in the previous round (" + previousRoundName + "). The selection process cannot proceed to the next round.", false);
                            gvStudentsForSelection.Visible = false;
                            btnSaveCurrentRound.Visible = false;
                            btnNextRound.Visible = false;
                            return;
                        }

                        string query = @"
                    SELECT 
                        s.StudentId,
                        s.Roll_No,
                        s.FullName as StudentName,
                        s.Department,
                        s.Year as Semester,
                        s.CGPA,
                        ISNULL(rs.IsSelected, 0) as IsSelected,
                        STUFF((SELECT ', ' + rs2.RoundName 
                               FROM tbl_RoundSelections rs2 
                               WHERE rs2.StudentID = s.StudentId 
                                 AND rs2.DriveID = @DriveId 
                                 AND rs2.IsSelected = 1
                               ORDER BY rs2.SelectionDate
                               FOR XML PATH('')), 1, 2, '') as PreviousSelections
                    FROM tbl_Students s
                    INNER JOIN tbl_DriveApplications da ON s.StudentId = da.StudentID
                    INNER JOIN tbl_RoundSelections rs_prev ON rs_prev.StudentID = s.StudentId 
                        AND rs_prev.DriveID = da.DriveID 
                        AND rs_prev.RoundName = @PreviousRoundName
                        AND rs_prev.IsSelected = 1
                    LEFT JOIN tbl_RoundSelections rs ON rs.StudentID = s.StudentId 
                        AND rs.DriveID = da.DriveID 
                        AND rs.RoundName = @RoundName
                    WHERE da.DriveID = @DriveId
                    ORDER BY s.Department, s.Year, s.FullName";

                        SqlCommand cmd = new SqlCommand(query, conn);
                        cmd.Parameters.AddWithValue("@DriveId", CurrentDriveId.Value);
                        cmd.Parameters.AddWithValue("@RoundName", CurrentRoundName);
                        cmd.Parameters.AddWithValue("@PreviousRoundName", previousRoundName);
                        conn.Open();
                        SqlDataAdapter da = new SqlDataAdapter(cmd);
                        da.Fill(dt);
                        conn.Close();

                        if (dt.Rows.Count > 0)
                        {
                            gvStudentsForSelection.DataSource = dt;
                            gvStudentsForSelection.DataBind();
                            gvStudentsForSelection.Visible = true;
                            btnSaveCurrentRound.Visible = true;

                            // Update selected count display
                            string script = "updateStudentCount();";
                            ClientScript.RegisterStartupScript(this.GetType(), "UpdateCount", script, true);
                        }
                        else
                        {
                            ShowMessage("No students found from the previous round selection.", false);
                            gvStudentsForSelection.Visible = false;
                            btnSaveCurrentRound.Visible = false;
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading students: " + ex.Message, true);
                System.Diagnostics.Debug.WriteLine("Error in LoadStudentsForRound: " + ex.ToString());
            }
        }

        private string GetPreviousRoundName()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = "SELECT RoundName FROM tbl_Rounds WHERE DriveId = @DriveId AND RoundOrder = @RoundOrder";
                    SqlCommand cmd = new SqlCommand(query, conn);
                    cmd.Parameters.AddWithValue("@DriveId", CurrentDriveId.Value);
                    cmd.Parameters.AddWithValue("@RoundOrder", CurrentRoundOrder - 1);

                    conn.Open();
                    object result = cmd.ExecuteScalar();
                    conn.Close();

                    return result != null ? result.ToString() : "";
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Error in GetPreviousRoundName: " + ex.Message);
                return "";
            }
        }

        private int GetTotalRounds()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = "SELECT COUNT(*) FROM tbl_Rounds WHERE DriveId = @DriveId";
                    SqlCommand cmd = new SqlCommand(query, conn);
                    cmd.Parameters.AddWithValue("@DriveId", CurrentDriveId.Value);

                    conn.Open();
                    int count = (int)cmd.ExecuteScalar();
                    conn.Close();

                    return count;
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Error in GetTotalRounds: " + ex.Message);
                return 0;
            }
        }

        protected void gvStudentsForSelection_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            if (e.Row.RowType == DataControlRowType.DataRow)
            {
                DataRowView rowView = (DataRowView)e.Row.DataItem;
                CheckBox chkSelect = (CheckBox)e.Row.FindControl("chkSelect");
                HiddenField hfStudentId = (HiddenField)e.Row.FindControl("hfStudentId");
                Label lblPreviousSelections = (Label)e.Row.FindControl("lblPreviousSelections");

                if (chkSelect != null && rowView["IsSelected"] != DBNull.Value)
                {
                    chkSelect.Checked = Convert.ToBoolean(rowView["IsSelected"]);
                }
                if (hfStudentId != null && rowView["StudentId"] != null)
                {
                    hfStudentId.Value = rowView["StudentId"].ToString();
                }
                if (lblPreviousSelections != null && rowView["PreviousSelections"] != DBNull.Value)
                {
                    string selections = rowView["PreviousSelections"].ToString();
                    if (!string.IsNullOrEmpty(selections))
                    {
                        lblPreviousSelections.Text = selections;
                    }
                    else
                    {
                        lblPreviousSelections.Text = "None";
                    }
                }
            }
        }

        protected void btnSaveCurrentRound_Click(object sender, EventArgs e)
{
    if (CurrentDriveId.HasValue && !string.IsNullOrEmpty(CurrentRoundName))
    {
        int selectedCount = 0;
        List<int> selectedStudents = new List<int>();

        foreach (GridViewRow row in gvStudentsForSelection.Rows)
        {
            CheckBox chkSelect = (CheckBox)row.FindControl("chkSelect");
            HiddenField hfStudentId = (HiddenField)row.FindControl("hfStudentId");

            if (chkSelect != null && hfStudentId != null)
            {
                int studentId = Convert.ToInt32(hfStudentId.Value);
                bool isSelected = chkSelect.Checked;

                if (isSelected)
                {
                    selectedCount++;
                    selectedStudents.Add(studentId);
                }

                SaveStudentSelection(studentId, CurrentDriveId.Value, CurrentRoundName, isSelected);
            }
        }

        if (selectedCount == 0)
        {
            ShowMessage("Warning: No students selected for " + CurrentRoundName + ". Are you sure you want to proceed?", true);
            return;
        }

        ShowMessage(selectedCount + " student(s) selected for " + CurrentRoundName + "!", false);

        // Check if this is the last round
        if (CurrentRoundOrder == GetTotalRounds())
        {
            UpdateDriveSelectedCount(CurrentDriveId.Value, selectedStudents);
            
            // The placement records are already saved in SaveStudentSelection -> CheckAndSavePlacement
            ShowMessage("Round completed! " + selectedCount + " student(s) have been placed!", false);
        }

        // Refresh data
        LoadRoundProgress();
        LoadSelectedStudentsSummaryWithFilter();
        LoadRoundWiseSummary();

        // Move to next round if available
        if (CurrentRoundOrder < GetTotalRounds())
        {
            LoadRoundForSelection();
        }
        else
        {
            ShowMessage("All rounds completed for this drive! " + GetSelectedCount() + " student(s) have been placed.", false);
            pnlRoundSelection.Visible = true;
            gvStudentsForSelection.Visible = false;
            btnSaveCurrentRound.Visible = false;
        }
    }
}
        private void SaveStudentSelection(int studentId, int driveId, string roundName, bool isSelected)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string checkQuery = @"SELECT COUNT(*) FROM tbl_RoundSelections 
                                WHERE DriveID = @DriveId AND StudentID = @StudentId AND RoundName = @RoundName";

                    SqlCommand checkCmd = new SqlCommand(checkQuery, conn);
                    checkCmd.Parameters.AddWithValue("@DriveId", driveId);
                    checkCmd.Parameters.AddWithValue("@StudentId", studentId);
                    checkCmd.Parameters.AddWithValue("@RoundName", roundName);

                    conn.Open();
                    int count = (int)checkCmd.ExecuteScalar();
                    conn.Close();

                    conn.Open();
                    if (count > 0)
                    {
                        string updateQuery = @"UPDATE tbl_RoundSelections 
                                     SET IsSelected = @IsSelected, 
                                         SelectionDate = GETDATE(),
                                         Remarks = @Remarks
                                     WHERE DriveID = @DriveId 
                                       AND StudentID = @StudentId 
                                       AND RoundName = @RoundName";

                        using (SqlCommand cmd = new SqlCommand(updateQuery, conn))
                        {
                            cmd.Parameters.AddWithValue("@DriveId", driveId);
                            cmd.Parameters.AddWithValue("@StudentId", studentId);
                            cmd.Parameters.AddWithValue("@RoundName", roundName);
                            cmd.Parameters.AddWithValue("@IsSelected", isSelected);
                            cmd.Parameters.AddWithValue("@Remarks", isSelected ? "Selected" : "Not Selected");
                            cmd.ExecuteNonQuery();
                        }
                    }
                    else
                    {
                        string insertQuery = @"INSERT INTO tbl_RoundSelections 
                                     (DriveID, StudentID, RoundName, IsSelected, SelectionDate, Remarks)
                                     VALUES 
                                     (@DriveId, @StudentId, @RoundName, @IsSelected, GETDATE(), @Remarks)";

                        using (SqlCommand cmd = new SqlCommand(insertQuery, conn))
                        {
                            cmd.Parameters.AddWithValue("@DriveId", driveId);
                            cmd.Parameters.AddWithValue("@StudentId", studentId);
                            cmd.Parameters.AddWithValue("@RoundName", roundName);
                            cmd.Parameters.AddWithValue("@IsSelected", isSelected);
                            cmd.Parameters.AddWithValue("@Remarks", isSelected ? "Selected" : "Not Selected");
                            cmd.ExecuteNonQuery();
                        }
                    }

                    // Check if this student has completed all rounds and save to tbl_Placement
                    if (isSelected)
                    {
                        CheckAndSavePlacement(studentId, driveId);
                    }

                    conn.Close();
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Error saving student selection: " + ex.Message);
            }
        }
        private void CheckAndSavePlacement(int studentId, int driveId)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    // Get total number of rounds for this drive
                    string getTotalRoundsQuery = "SELECT COUNT(*) FROM tbl_Rounds WHERE DriveId = @DriveId";
                    SqlCommand totalRoundsCmd = new SqlCommand(getTotalRoundsQuery, conn);
                    totalRoundsCmd.Parameters.AddWithValue("@DriveId", driveId);

                    conn.Open();
                    int totalRounds = (int)totalRoundsCmd.ExecuteScalar();

                    // Get number of rounds this student has been selected in for this drive
                    string getSelectedRoundsQuery = @"
                SELECT COUNT(*) 
                FROM tbl_RoundSelections 
                WHERE DriveID = @DriveId 
                  AND StudentID = @StudentId 
                  AND IsSelected = 1";

                    SqlCommand selectedRoundsCmd = new SqlCommand(getSelectedRoundsQuery, conn);
                    selectedRoundsCmd.Parameters.AddWithValue("@DriveId", driveId);
                    selectedRoundsCmd.Parameters.AddWithValue("@StudentId", studentId);
                    int selectedRounds = (int)selectedRoundsCmd.ExecuteScalar();

                    // If student has been selected in all rounds, they are placed
                    if (selectedRounds == totalRounds)
                    {
                        // Get drive details for placement record
                        string getDriveDetailsQuery = @"
                    SELECT d.Company_Name, d.Package, d.Date
                    FROM tbl_Drive d
                    WHERE d.DriveId = @DriveId";

                        SqlCommand driveDetailsCmd = new SqlCommand(getDriveDetailsQuery, conn);
                        driveDetailsCmd.Parameters.AddWithValue("@DriveId", driveId);

                        using (SqlDataReader reader = driveDetailsCmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                string companyName = reader["Company_Name"].ToString();
                                decimal package = Convert.ToDecimal(reader["Package"]);
                                DateTime driveDate = Convert.ToDateTime(reader["Date"]);

                                // Check if placement record already exists
                                string checkPlacementQuery = @"
                            SELECT COUNT(*) 
                            FROM tbl_Placements 
                            WHERE StudentID = @StudentId 
                              AND CompanyName = @CompanyName";

                                SqlCommand checkPlacementCmd = new SqlCommand(checkPlacementQuery, conn);
                                checkPlacementCmd.Parameters.AddWithValue("@StudentId", studentId);
                                checkPlacementCmd.Parameters.AddWithValue("@CompanyName", companyName);
                                int existingCount = (int)checkPlacementCmd.ExecuteScalar();

                                if (existingCount == 0)
                                {
                                    // Insert into tbl_Placement
                                    string insertPlacementQuery = @"
                                INSERT INTO tbl_Placements 
                                (StudentID, CompanyName, Package, PlacementDate)
                                VALUES 
                                (@StudentId, @CompanyName, @Package, @PlacementDate)";

                                    SqlCommand insertCmd = new SqlCommand(insertPlacementQuery, conn);
                                    insertCmd.Parameters.AddWithValue("@StudentId", studentId);
                                    insertCmd.Parameters.AddWithValue("@CompanyName", companyName);
                                    insertCmd.Parameters.AddWithValue("@Package", package);
                                    insertCmd.Parameters.AddWithValue("@PlacementDate", driveDate);
                                    insertCmd.ExecuteNonQuery();

                                    // Use string.Format instead of string interpolation
                                    System.Diagnostics.Debug.WriteLine(string.Format("Placement record created for Student ID: {0} at {1}", studentId, companyName));
                                }
                            }
                        }
                    }
                    conn.Close();
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Error checking/saving placement: " + ex.Message);
            }
        }
        private void UpdateDriveSelectedCount(int driveId, List<int> selectedStudents)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string updateQuery = "UPDATE tbl_Drive SET Selected = @SelectedCount WHERE DriveId = @DriveId";
                    SqlCommand cmd = new SqlCommand(updateQuery, conn);
                    cmd.Parameters.AddWithValue("@SelectedCount", selectedStudents.Count);
                    cmd.Parameters.AddWithValue("@DriveId", driveId);

                    conn.Open();
                    cmd.ExecuteNonQuery();
                    conn.Close();
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Error updating drive selected count: " + ex.Message);
            }
        }

        protected void btnPreviousRound_Click(object sender, EventArgs e)
        {
            if (CurrentDriveId.HasValue && CurrentRoundOrder > 1)
            {
                // Get previous round
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = "SELECT RoundId, RoundName, RoundOrder FROM tbl_Rounds WHERE DriveId = @DriveId AND RoundOrder = @RoundOrder";
                    SqlCommand cmd = new SqlCommand(query, conn);
                    cmd.Parameters.AddWithValue("@DriveId", CurrentDriveId.Value);
                    cmd.Parameters.AddWithValue("@RoundOrder", CurrentRoundOrder - 1);

                    conn.Open();
                    SqlDataReader reader = cmd.ExecuteReader();
                    if (reader.Read())
                    {
                        CurrentRoundId = Convert.ToInt32(reader["RoundId"]);
                        CurrentRoundName = reader["RoundName"].ToString();
                        CurrentRoundOrder = Convert.ToInt32(reader["RoundOrder"]);

                        hfCurrentRoundId.Value = CurrentRoundId.ToString();
                        hfCurrentRoundName.Value = CurrentRoundName;
                        hfCurrentRoundOrder.Value = CurrentRoundOrder.ToString();

                        lblCurrentRound.Text = CurrentRoundName;
                        LoadStudentsForRound();

                        btnPreviousRound.Visible = (CurrentRoundOrder > 1);
                        btnNextRound.Visible = true;
                        btnSaveCurrentRound.Visible = true;
                    }
                    conn.Close();
                }
            }
        }

        protected void btnNextRound_Click(object sender, EventArgs e)
        {
            if (CurrentDriveId.HasValue && CurrentRoundOrder < GetTotalRounds())
            {
                // Get next round
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = "SELECT RoundId, RoundName, RoundOrder FROM tbl_Rounds WHERE DriveId = @DriveId AND RoundOrder = @RoundOrder";
                    SqlCommand cmd = new SqlCommand(query, conn);
                    cmd.Parameters.AddWithValue("@DriveId", CurrentDriveId.Value);
                    cmd.Parameters.AddWithValue("@RoundOrder", CurrentRoundOrder + 1);

                    conn.Open();
                    SqlDataReader reader = cmd.ExecuteReader();
                    if (reader.Read())
                    {
                        CurrentRoundId = Convert.ToInt32(reader["RoundId"]);
                        CurrentRoundName = reader["RoundName"].ToString();
                        CurrentRoundOrder = Convert.ToInt32(reader["RoundOrder"]);

                        hfCurrentRoundId.Value = CurrentRoundId.ToString();
                        hfCurrentRoundName.Value = CurrentRoundName;
                        hfCurrentRoundOrder.Value = CurrentRoundOrder.ToString();

                        lblCurrentRound.Text = CurrentRoundName;
                        LoadStudentsForRound();

                        btnPreviousRound.Visible = true;
                        btnNextRound.Visible = (CurrentRoundOrder < GetTotalRounds());
                        btnSaveCurrentRound.Visible = true;
                    }
                    conn.Close();
                }
            }
        }

        // NEW: Load selected students summary with filter
        // Load selected students summary with filter
        private void LoadSelectedStudentsSummaryWithFilter()
        {
            try
            {
                string filter = hfStudentFilter.Value;
                int totalRounds = GetTotalRounds();

                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    // First, get all selected students with their round selections ordered properly
                    string query = @"
                SELECT 
                    s.Roll_No,
                    s.FullName as StudentName,
                    s.Department,
                    STUFF((SELECT ', ' + r.RoundName 
                           FROM tbl_RoundSelections rs2
                           INNER JOIN tbl_Rounds r ON rs2.RoundName = r.RoundName AND rs2.DriveID = r.DriveId
                           WHERE rs2.StudentID = s.StudentId 
                             AND rs2.DriveID = @DriveId 
                             AND rs2.IsSelected = 1
                           ORDER BY r.RoundOrder
                           FOR XML PATH('')), 1, 2, '') as SelectedRounds,
                    COUNT(rs.StudentID) as TotalSelections,
                    CONVERT(VARCHAR, MAX(rs.SelectionDate), 106) as LatestSelectionDate
                FROM tbl_Students s
                INNER JOIN tbl_RoundSelections rs ON s.StudentId = rs.StudentID
                WHERE rs.DriveID = @DriveId AND rs.IsSelected = 1
                GROUP BY s.Roll_No, s.FullName, s.Department, s.StudentId
                HAVING 1=1";

                    // Apply filter based on selection count
                    if (filter == "round1")
                    {
                        query += " AND COUNT(rs.StudentID) = 1";
                    }
                    else if (filter == "round2")
                    {
                        query += " AND COUNT(rs.StudentID) = 2";
                    }
                    else if (filter == "round3")
                    {
                        query += " AND COUNT(rs.StudentID) = 3";
                    }
                    else if (filter == "placed")
                    {
                        query += " AND COUNT(rs.StudentID) = @TotalRounds";
                    }

                    query += " ORDER BY s.Department, s.FullName";

                    SqlCommand cmd = new SqlCommand(query, conn);
                    cmd.Parameters.AddWithValue("@DriveId", CurrentDriveId.Value);
                    if (filter == "placed")
                    {
                        cmd.Parameters.AddWithValue("@TotalRounds", totalRounds);
                    }

                    SqlDataAdapter da = new SqlDataAdapter(cmd);
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    // Add PlacementStatus column
                    dt.Columns.Add("PlacementStatus", typeof(string));
                    foreach (DataRow row in dt.Rows)
                    {
                        int selections = Convert.ToInt32(row["TotalSelections"]);
                        if (selections == totalRounds)
                        {
                            row["PlacementStatus"] = "🏆 PLACED";
                        }
                        else
                        {
                            row["PlacementStatus"] = "Round " + selections + " Selected";
                        }
                    }

                    gvSelectedStudents.DataSource = dt;
                    gvSelectedStudents.DataBind();

                    // Update filter counts
                    UpdateFilterCounts(conn, totalRounds);
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading selected students: " + ex.Message, true);
                System.Diagnostics.Debug.WriteLine("Error in LoadSelectedStudentsSummaryWithFilter: " + ex.ToString());
            }
        }

        
        private void UpdateFilterCounts(SqlConnection conn, int totalRounds)
        {
            try
            {
                // Get all counts in one query - using proper joins
                string query = @"
            SELECT 
                COUNT(CASE WHEN SelectionCount = 1 THEN 1 END) as Round1Count,
                COUNT(CASE WHEN SelectionCount = 2 THEN 1 END) as Round2Count,
                COUNT(CASE WHEN SelectionCount = 3 THEN 1 END) as Round3Count,
                COUNT(CASE WHEN SelectionCount = @TotalRounds THEN 1 END) as PlacedCount,
                COUNT(*) as AllCount
            FROM (
                SELECT COUNT(rs.StudentID) as SelectionCount
                FROM tbl_RoundSelections rs
                WHERE rs.DriveID = @DriveId AND rs.IsSelected = 1
                GROUP BY rs.StudentID
            ) as SubQuery";

                SqlCommand cmd = new SqlCommand(query, conn);
                cmd.Parameters.AddWithValue("@DriveId", CurrentDriveId.Value);
                cmd.Parameters.AddWithValue("@TotalRounds", totalRounds);

                if (conn.State != ConnectionState.Open)
                    conn.Open();

                using (SqlDataReader reader = cmd.ExecuteReader())
                {
                    if (reader.Read())
                    {
                        // Use string.Format instead of string interpolation
                        string script = string.Format(@"
                    setTimeout(function() {{
                        var allSpan = document.getElementById('allCount');
                        var round1Span = document.getElementById('round1Count');
                        var round2Span = document.getElementById('round2Count');
                        var round3Span = document.getElementById('round3Count');
                        var placedSpan = document.getElementById('placedCount');
                        if(allSpan) allSpan.innerHTML = '{0}';
                        if(round1Span) round1Span.innerHTML = '{1}';
                        if(round2Span) round2Span.innerHTML = '{2}';
                        if(round3Span) round3Span.innerHTML = '{3}';
                        if(placedSpan) placedSpan.innerHTML = '{4}';
                    }}, 100);
                ",
                            reader["AllCount"],
                            reader["Round1Count"],
                            reader["Round2Count"],
                            reader["Round3Count"],
                            reader["PlacedCount"]
                        );

                        ClientScript.RegisterStartupScript(this.GetType(), "UpdateFilterCounts", script, true);
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Error updating filter counts: " + ex.Message);
            }
        }
        protected void btnApplyFilter_Click(object sender, EventArgs e)
        {
            LoadSelectedStudentsSummaryWithFilter();
        }

        protected void gvSelectedStudents_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            if (e.Row.RowType == DataControlRowType.DataRow)
            {
                DataRowView rowView = (DataRowView)e.Row.DataItem;
                Label lblPlacementStatus = (Label)e.Row.FindControl("lblPlacementStatus");

                if (lblPlacementStatus != null && rowView["PlacementStatus"] != null)
                {
                    lblPlacementStatus.Text = rowView["PlacementStatus"].ToString();
                }
            }
        }

        private void LoadRoundWiseSummary()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = @"
                SELECT 
                    r.RoundName,
                    r.RoundOrder,
                    ISNULL(COUNT(rs.StudentID), 0) as SelectedCount,
                    CONVERT(VARCHAR, MAX(rs.SelectionDate), 106) as SelectionDate
                FROM tbl_Rounds r
                LEFT JOIN tbl_RoundSelections rs ON r.RoundName = rs.RoundName 
                    AND rs.DriveID = @DriveId 
                    AND rs.IsSelected = 1
                WHERE r.DriveId = @DriveId
                GROUP BY r.RoundName, r.RoundOrder
                ORDER BY r.RoundOrder";

                    SqlCommand cmd = new SqlCommand(query, conn);
                    cmd.Parameters.AddWithValue("@DriveId", CurrentDriveId.Value);

                    SqlDataAdapter da = new SqlDataAdapter(cmd);
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    gvRoundSummary.DataSource = dt;
                    gvRoundSummary.DataBind();
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading round summary: " + ex.Message, true);
                System.Diagnostics.Debug.WriteLine("Error in LoadRoundWiseSummary: " + ex.ToString());
            }
        }

        private void LoadSelectionHistory()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    string query = @"SELECT TOP 10 c.Organisation as Company_Name, 
                                   CONVERT(VARCHAR, d.Date, 106) as Date,
                                   ISNULL(d.Selected, 0) as Selected,
                                   (SELECT COUNT(DISTINCT RoundName) FROM tbl_RoundSelections rs WHERE rs.DriveID = d.DriveId) as RoundCount
                                   FROM tbl_Drive d
                                   INNER JOIN tbl_Company c ON d.CompanyId = c.CompanyId
                                   ORDER BY d.Date DESC";

                    SqlDataAdapter da = new SqlDataAdapter(query, conn);
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    dt.Columns.Add("Rounds", typeof(string));
                    foreach (DataRow row in dt.Rows)
                    {
                        row["Rounds"] = row["RoundCount"].ToString() + " round(s)";
                    }

                    gvSelectionHistory.DataSource = dt;
                    gvSelectionHistory.DataBind();
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading selection history: " + ex.Message, true);
            }
        }

        private void LoadPlacementRecords()
{
    try
    {
        using (SqlConnection conn = new SqlConnection(connectionString))
        {
            string query = @"
                SELECT 
                    p.PlacementID,
                    p.StudentID,
                    s.Roll_No,
                    s.FullName as StudentName,
                    s.Department,
                    p.CompanyName,
                    p.Package,
                    CONVERT(VARCHAR, p.PlacementDate, 106) as PlacementDate
                FROM tbl_Placements p
                INNER JOIN tbl_Students s ON p.StudentID = s.StudentId
                ORDER BY p.PlacementDate DESC, s.Department, s.FullName";

            SqlDataAdapter da = new SqlDataAdapter(query, conn);
            DataTable dt = new DataTable();
            da.Fill(dt);

            gvPlacementRecords.DataSource = dt;
            gvPlacementRecords.DataBind();
        }
    }
    catch (Exception ex)
    {
        ShowMessage("Error loading placement records: " + ex.Message, true);
        System.Diagnostics.Debug.WriteLine("Error in LoadPlacementRecords: " + ex.ToString());
    }
}

protected void gvPlacementRecords_PageIndexChanging(object sender, GridViewPageEventArgs e)
{
    gvPlacementRecords.PageIndex = e.NewPageIndex;
    LoadPlacementRecords();
}
        protected void gvSelectedStudents_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvSelectedStudents.PageIndex = e.NewPageIndex;
            LoadSelectedStudentsSummaryWithFilter();
        }

        protected void gvSelectionHistory_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvSelectionHistory.PageIndex = e.NewPageIndex;
            LoadSelectionHistory();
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

        #endregion

        #region Validation Methods

        protected void cvDepartments_ServerValidate(object source, ServerValidateEventArgs args)
        {
            bool isDepartmentSelected = false;

            foreach (ListItem item in cblDepartments.Items)
            {
                if (item.Selected)
                {
                    isDepartmentSelected = true;
                    break;
                }
            }

            args.IsValid = isDepartmentSelected;
        }

        protected void cvRounds_ServerValidate(object source, ServerValidateEventArgs args)
        {
            bool hasRounds = false;

            if (TempRounds != null && TempRounds.Count > 0)
            {
                hasRounds = true;
            }

            args.IsValid = hasRounds;
        }

        #endregion
    }

    [Serializable]
    public class RoundDefinition
    {
        public string TempId { get; set; }
        public string RoundName { get; set; }
        public int RoundOrder { get; set; }
    }

    [Serializable]
    public class RoundData
    {
        public string RoundName { get; set; }
    }
}