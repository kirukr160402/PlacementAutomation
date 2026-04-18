using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.IO;
using System.Text;

namespace Placement_Automation
{
    public partial class AddOffer : System.Web.UI.Page
    {
        string conStr = ConfigurationManager.ConnectionStrings["PlacementConnectionString"].ConnectionString;
        private int studentId = 0;
        private int driveId = 0;

        protected void Page_Load(object sender, EventArgs e)
        {
            // Check if user is Placement Coordinator (Role ID = 1)
            if (Session["UserRole"] == null || Convert.ToInt32(Session["UserRole"]) != 1)
            {
                Response.Redirect("Unauthorized.aspx");
                return;
            }

            if (!IsPostBack)
            {
                // Check if StudentID is passed in query string
                if (Request.QueryString["StudentID"] != null && Request.QueryString["StudentID"] != "")
                {
                    // Load from query string
                    studentId = Convert.ToInt32(Request.QueryString["StudentID"]);
                    hfStudentID.Value = studentId.ToString();

                    LoadStudentDetails();
                    LoadDrivesForStudent();
                    LoadOffersList();

                    pnlStudentSelection.Visible = false;
                    pnlStudentInfo.Visible = true;
                    ddlDrive.Enabled = true;
                    btnSave.Enabled = true;
                }
                else
                {
                    // Show student selection dropdown
                    LoadAllEligibleStudents();
                    pnlStudentSelection.Visible = true;
                    pnlStudentInfo.Visible = false;
                    ddlDrive.Enabled = false;
                    btnSave.Enabled = false;
                }
            }
        }

        private void LoadAllEligibleStudents()
        {
            try
            {
                using (SqlConnection con = new SqlConnection(conStr))
                {
                    // Get students who have completed all rounds in any drive
                    string query = @"
                        SELECT DISTINCT s.StudentID, s.Roll_No, s.FullName, s.Department
                        FROM tbl_Students s
                        WHERE EXISTS (
                            SELECT 1 
                            FROM tbl_RoundSelections rs
                            INNER JOIN tbl_Rounds r ON rs.DriveID = r.DriveId AND rs.RoundName = r.RoundName
                            WHERE rs.StudentID = s.StudentID 
                              AND rs.IsSelected = 1
                              AND r.RoundOrder = (SELECT MAX(RoundOrder) FROM tbl_Rounds WHERE DriveId = rs.DriveID)
                        )
                        ORDER BY s.Department, s.FullName";

                    SqlCommand cmd = new SqlCommand(query, con);
                    con.Open();
                    SqlDataReader reader = cmd.ExecuteReader();
                    DataTable dt = new DataTable();
                    dt.Load(reader);
                    con.Close();

                    ddlStudent.DataSource = dt;
                    ddlStudent.DataTextField = "FullName";
                    ddlStudent.DataValueField = "StudentID";
                    ddlStudent.DataBind();

                    ddlStudent.Items.Insert(0, new ListItem("-- Select Student --", ""));

                    // Add roll number to display text
                    foreach (DataRow row in dt.Rows)
                    {
                        ListItem item = ddlStudent.Items.FindByValue(row["StudentID"].ToString());
                        if (item != null)
                        {
                            item.Text = row["FullName"].ToString() + " (" + row["Roll_No"].ToString() + ") - " + row["Department"].ToString();
                        }
                    }

                    if (dt.Rows.Count == 0)
                    {
                        ShowMessage("No students have completed all selection rounds yet.", true);
                        btnSave.Enabled = false;
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading students: " + ex.Message, true);
            }
        }

        protected void ddlStudent_SelectedIndexChanged(object sender, EventArgs e)
        {
            if (!string.IsNullOrEmpty(ddlStudent.SelectedValue))
            {
                studentId = Convert.ToInt32(ddlStudent.SelectedValue);
                hfStudentID.Value = studentId.ToString();

                LoadStudentDetails();
                LoadDrivesForStudent();
                LoadOffersList();

                pnlStudentSelection.Visible = false;
                pnlStudentInfo.Visible = true;
                ddlDrive.Enabled = true;
                btnSave.Enabled = true;
            }
        }

        private void LoadStudentDetails()
        {
            try
            {
                using (SqlConnection con = new SqlConnection(conStr))
                {
                    string query = @"
                        SELECT Roll_No, FullName, Department, CGPA
                        FROM tbl_Students 
                        WHERE StudentID = @StudentID";

                    SqlCommand cmd = new SqlCommand(query, con);
                    cmd.Parameters.AddWithValue("@StudentID", hfStudentID.Value);

                    con.Open();
                    SqlDataReader reader = cmd.ExecuteReader();

                    if (reader.Read())
                    {
                        lblRegisterNo.Text = reader["Roll_No"] != DBNull.Value ? reader["Roll_No"].ToString() : "N/A";
                        lblStudentName.Text = reader["FullName"] != DBNull.Value ? reader["FullName"].ToString() : "N/A";
                        lblDepartment.Text = reader["Department"] != DBNull.Value ? reader["Department"].ToString() : "N/A";
                        lblCGPA.Text = reader["CGPA"] != DBNull.Value ? Convert.ToDecimal(reader["CGPA"]).ToString("F2") : "N/A";
                    }
                    else
                    {
                        ShowMessage("Student not found.", true);
                        btnSave.Enabled = false;
                    }
                    reader.Close();

                    // Load rounds completed by this student
                    LoadRoundsCompleted();
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading student details: " + ex.Message, true);
                btnSave.Enabled = false;
            }
        }

        private void LoadRoundsCompleted()
        {
            try
            {
                using (SqlConnection con = new SqlConnection(conStr))
                {
                    // Get all rounds where student was selected
                    string query = @"
                        SELECT 
                            d.Company_Name,
                            rs.RoundName, 
                            r.RoundOrder, 
                            rs.DriveID,
                            rs.SelectionDate
                        FROM tbl_RoundSelections rs
                        INNER JOIN tbl_Drive d ON rs.DriveID = d.DriveId
                        INNER JOIN tbl_Rounds r ON rs.DriveID = r.DriveId AND rs.RoundName = r.RoundName
                        WHERE rs.StudentID = @StudentID AND rs.IsSelected = 1
                        ORDER BY d.Company_Name, r.RoundOrder";

                    SqlCommand cmd = new SqlCommand(query, con);
                    cmd.Parameters.AddWithValue("@StudentID", hfStudentID.Value);

                    con.Open();
                    SqlDataReader reader = cmd.ExecuteReader();

                    StringBuilder roundsList = new StringBuilder();
                    string currentCompany = "";
                    int maxRoundOrder = 0;
                    int lastDriveId = 0;
                    int totalRoundsForLastDrive = 0;

                    while (reader.Read())
                    {
                        string companyName = reader["Company_Name"].ToString();
                        string roundName = reader["RoundName"].ToString();
                        string selectionDate = reader["selectionDate"].ToString();
                        int roundOrder = Convert.ToInt32(reader["RoundOrder"]);
                        int currentDriveId = Convert.ToInt32(reader["DriveID"]);

                        // Add company header if new company
                        if (currentCompany != companyName)
                        {
                            if (currentCompany != "")
                            {
                                roundsList.Append("<br/>");
                            }
                            roundsList.Append("<strong>" + companyName + ":</strong> ");
                            currentCompany = companyName;
                        }

                        roundsList.Append("<span class='round-badge'>✓ " + companyName + "[" + selectionDate + "] - " + roundName + "</span> ");

                        if (roundOrder > maxRoundOrder)
                        {
                            maxRoundOrder = roundOrder;
                            lastDriveId = currentDriveId;
                        }
                    }

                    reader.Close();
                    con.Close();


                    if (roundsList.Length > 0)
                    {
                        lblRoundsCompleted.Text = roundsList.ToString();
                        pnlRoundsCompleted.Visible = true;

                        // Get total rounds for the last drive
                        string totalRoundsQuery = "SELECT COUNT(*) FROM tbl_Rounds WHERE DriveId = @DriveId";
                        SqlCommand totalCmd = new SqlCommand(totalRoundsQuery, con);
                        totalCmd.Parameters.AddWithValue("@DriveId", lastDriveId);
                        con.Open();
                        totalRoundsForLastDrive = (int)totalCmd.ExecuteScalar();
                        con.Close();

                        // Check if student completed all rounds
                        if (maxRoundOrder == totalRoundsForLastDrive && totalRoundsForLastDrive > 0)
                        {
                            lblSelectionStatus.Text = "✓ Selected (All Rounds Completed)";
                            lblSelectionStatus.BackColor = System.Drawing.Color.FromName("#28a745");
                        }
                        else
                        {
                            lblSelectionStatus.Text = "⏳ In Progress";
                            lblSelectionStatus.BackColor = System.Drawing.Color.FromName("#ffc107");
                            btnSave.Enabled = false;
                            ShowMessage("Student has not completed all rounds yet. Cannot generate offer.", true);
                        }
                    }
                    else
                    {
                        lblSelectionStatus.Text = "❌ Not Selected";
                        lblSelectionStatus.BackColor = System.Drawing.Color.FromName("#dc3545");
                        btnSave.Enabled = false;
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Error loading rounds: " + ex.Message);
            }
        }

        private void LoadDrivesForStudent()
        {
            try
            {
                using (SqlConnection con = new SqlConnection(conStr))
                {
                    // First, check if the student has any selections at all
                    string checkSelectionsQuery = @"
                        SELECT COUNT(*) FROM tbl_RoundSelections 
                        WHERE StudentID = @StudentID AND IsSelected = 1";

                    SqlCommand checkCmd = new SqlCommand(checkSelectionsQuery, con);
                    checkCmd.Parameters.AddWithValue("@StudentID", hfStudentID.Value);

                    con.Open();
                    int selectionCount = (int)checkCmd.ExecuteScalar();
                    con.Close();

                    if (selectionCount == 0)
                    {
                        ShowMessage("This student has not been selected in any rounds yet.", true);
                        btnSave.Enabled = false;
                        return;
                    }

                    // Get drives where student was selected in the final round
                    string query = @"
                        SELECT 
                            d.DriveId, 
                            d.Company_Name, 
                            CONVERT(VARCHAR, d.Date, 106) as DriveDate,
                            d.Location, 
                            d.Package
                        FROM tbl_Drive d
                        WHERE EXISTS (
                            SELECT 1 
                            FROM tbl_RoundSelections rs
                            INNER JOIN tbl_Rounds r ON rs.DriveID = r.DriveId AND rs.RoundName = r.RoundName
                            WHERE rs.StudentID = @StudentID 
                              AND rs.IsSelected = 1
                              AND rs.DriveID = d.DriveId
                              AND r.RoundOrder = (
                                  SELECT MAX(RoundOrder) 
                                  FROM tbl_Rounds 
                                  WHERE DriveId = d.DriveId
                              )
                        )
                        ORDER BY d.Date DESC";

                    SqlCommand cmd = new SqlCommand(query, con);
                    cmd.Parameters.AddWithValue("@StudentID", hfStudentID.Value);

                    con.Open();
                    SqlDataReader reader = cmd.ExecuteReader();
                    DataTable dt = new DataTable();
                    dt.Load(reader);
                    con.Close();

                    ddlDrive.DataSource = dt;
                    ddlDrive.DataTextField = "Company_Name";
                    ddlDrive.DataValueField = "DriveId";
                    ddlDrive.DataBind();

                    ddlDrive.Items.Insert(0, new ListItem("-- Select Drive --", ""));

                    // Update dropdown to show Company Name and Drive Date
                    foreach (DataRow row in dt.Rows)
                    {
                        ListItem item = ddlDrive.Items.FindByValue(row["DriveId"].ToString());
                        if (item != null)
                        {
                            string driveDate = row["DriveDate"] != DBNull.Value ? row["DriveDate"].ToString() : "Date N/A";
                            item.Text = row["Company_Name"].ToString() + " - " + driveDate + " (Final Round)";
                        }
                    }

                    if (dt.Rows.Count == 0)
                    {
                        ShowMessage("No drives found where this student was selected in the final round. The student may not have completed all rounds.", true);
                        btnSave.Enabled = false;
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading drives: " + ex.Message, true);
                btnSave.Enabled = false;
            }
        }

        private void LoadOffersList()
        {
            try
            {
                using (SqlConnection con = new SqlConnection(conStr))
                {
                    string query = @"
                        SELECT 
                            po.OfferID,
                            po.Designation,
                            po.Package,
                            CONVERT(VARCHAR, po.OfferDate, 106) as OfferDate,
                            po.OfferLetterPath,
                            d.Company_Name
                        FROM tbl_PlacementOffers po
                        INNER JOIN tbl_Drive d ON po.DriveID = d.DriveId
                        WHERE po.StudentID = @StudentID
                        ORDER BY po.OfferDate DESC";

                    SqlCommand cmd = new SqlCommand(query, con);
                    cmd.Parameters.AddWithValue("@StudentID", hfStudentID.Value);

                    SqlDataAdapter da = new SqlDataAdapter(cmd);
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    gvOffers.DataSource = dt;
                    gvOffers.DataBind();
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading offers: " + ex.Message, true);
            }
        }

        protected void ddlDrive_SelectedIndexChanged(object sender, EventArgs e)
        {
            if (!string.IsNullOrEmpty(ddlDrive.SelectedValue))
            {
                driveId = Convert.ToInt32(ddlDrive.SelectedValue);
                hfDriveID.Value = driveId.ToString();
                LoadDriveDetails();
            }
            else
            {
                pnlDriveDetails.Visible = false;
            }
        }

        private void LoadDriveDetails()
        {
            try
            {
                using (SqlConnection con = new SqlConnection(conStr))
                {
                    string query = @"
                        SELECT Company_Name, Location, Package 
                        FROM tbl_Drive 
                        WHERE DriveId = @DriveId";

                    SqlCommand cmd = new SqlCommand(query, con);
                    cmd.Parameters.AddWithValue("@DriveId", driveId);

                    con.Open();
                    SqlDataReader reader = cmd.ExecuteReader();

                    if (reader.Read())
                    {
                        lblDriveCompany.Text = reader["Company_Name"].ToString();
                        lblDriveLocation.Text = reader["Location"].ToString();
                        lblDrivePackage.Text = reader["Package"] != DBNull.Value ? reader["Package"].ToString() + " LPA" : "N/A";
                        txtPackage.Text = reader["Package"] != DBNull.Value ? reader["Package"].ToString() : "";
                        pnlDriveDetails.Visible = true;
                    }
                    reader.Close();
                    con.Close();

                    // Also load final round info
                    LoadFinalRoundInfo();
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading drive details: " + ex.Message, true);
            }
        }

        private void LoadFinalRoundInfo()
        {
            try
            {
                using (SqlConnection con = new SqlConnection(conStr))
                {
                    string query = @"
                        SELECT r.RoundName, rs.SelectionDate
                        FROM tbl_RoundSelections rs
                        INNER JOIN tbl_Rounds r ON rs.DriveID = r.DriveId AND rs.RoundName = r.RoundName
                        WHERE rs.StudentID = @StudentID 
                          AND rs.DriveID = @DriveId 
                          AND rs.IsSelected = 1
                          AND r.RoundOrder = (SELECT MAX(RoundOrder) FROM tbl_Rounds WHERE DriveId = rs.DriveID)";

                    SqlCommand cmd = new SqlCommand(query, con);
                    cmd.Parameters.AddWithValue("@StudentID", hfStudentID.Value);
                    cmd.Parameters.AddWithValue("@DriveId", driveId);

                    con.Open();
                    SqlDataReader reader = cmd.ExecuteReader();

                    if (reader.Read())
                    {
                        string finalRound = reader["RoundName"].ToString();
                        DateTime selectionDate = Convert.ToDateTime(reader["SelectionDate"]);

                        // Add a note about final round selection
                        ShowMessage("Student was selected in " + finalRound + " on " + selectionDate.ToString("dd-MMM-yyyy") + ".", false);
                    }
                    reader.Close();
                    con.Close();
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Error loading final round info: " + ex.Message);
            }
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            try
            {
                // Validate inputs
                if (string.IsNullOrEmpty(ddlDrive.SelectedValue) || ddlDrive.SelectedValue == "")
                {
                    ShowMessage("Please select a drive.", true);
                    return;
                }

                if (string.IsNullOrEmpty(txtDesignation.Text.Trim()))
                {
                    ShowMessage("Please enter designation.", true);
                    return;
                }

                decimal package;
                if (!decimal.TryParse(txtPackage.Text, out package))
                {
                    ShowMessage("Please enter a valid package amount.", true);
                    return;
                }

                if (package <= 0)
                {
                    ShowMessage("Package amount must be greater than 0.", true);
                    return;
                }

                int selectedDriveId = Convert.ToInt32(ddlDrive.SelectedValue);
                string offerLetterPath = "";

                // Handle file upload
                if (fuOfferLetter.HasFile)
                {
                    string fileExtension = Path.GetExtension(fuOfferLetter.FileName).ToLower();
                    if (fileExtension != ".pdf" && fileExtension != ".jpg" && fileExtension != ".jpeg" && fileExtension != ".png")
                    {
                        ShowMessage("Only PDF, JPG, JPEG, and PNG files are allowed.", true);
                        return;
                    }

                    if (fuOfferLetter.PostedFile.ContentLength > 5 * 1024 * 1024)
                    {
                        ShowMessage("File size cannot exceed 5MB.", true);
                        return;
                    }

                    string uploadFolder = Server.MapPath("~/Uploads/OfferLetters/");
                    if (!Directory.Exists(uploadFolder))
                    {
                        Directory.CreateDirectory(uploadFolder);
                    }

                    string fileName = DateTime.Now.ToString("yyyyMMdd_HHmmss_") + Path.GetFileNameWithoutExtension(fuOfferLetter.FileName) + fileExtension;
                    string filePath = Path.Combine(uploadFolder, fileName);
                    fuOfferLetter.SaveAs(filePath);
                    offerLetterPath = "~/Uploads/OfferLetters/" + fileName;

                    lblFileName.Text = "Selected: " + fuOfferLetter.FileName;
                }

                // Save to database
                using (SqlConnection con = new SqlConnection(conStr))
                {
                    con.Open();
                    SqlTransaction transaction = con.BeginTransaction();

                    try
                    {
                        // Check if placement already exists for this student and drive
                        string checkQuery = @"
                            SELECT COUNT(*) FROM tbl_PlacementOffers 
                            WHERE StudentID = @StudentID AND DriveID = @DriveID";

                        SqlCommand checkCmd = new SqlCommand(checkQuery, con, transaction);
                        checkCmd.Parameters.AddWithValue("@StudentID", hfStudentID.Value);
                        checkCmd.Parameters.AddWithValue("@DriveID", selectedDriveId);

                        int existingCount = (int)checkCmd.ExecuteScalar();

                        if (existingCount == 0)
                        {
                            // Insert into tbl_PlacementOffers
                            string query1 = @"
                                INSERT INTO tbl_PlacementOffers 
                                (StudentID, DriveID, OfferLetterPath, OfferDate, Package, Designation) 
                                VALUES 
                                (@StudentID, @DriveID, @OfferLetterPath, GETDATE(), @Package, @Designation)";

                            SqlCommand cmd1 = new SqlCommand(query1, con, transaction);
                            cmd1.Parameters.AddWithValue("@StudentID", hfStudentID.Value);
                            cmd1.Parameters.AddWithValue("@DriveID", selectedDriveId);
                            cmd1.Parameters.AddWithValue("@Package", package);
                            cmd1.Parameters.AddWithValue("@Designation", txtDesignation.Text.Trim());
                            cmd1.Parameters.AddWithValue("@OfferLetterPath", string.IsNullOrEmpty(offerLetterPath) ? (object)DBNull.Value : offerLetterPath);
                            cmd1.ExecuteNonQuery();

                            // Update NoOfOffers in tbl_Students
                            string query2 = @"
                                UPDATE tbl_Students 
                                SET NoOfOffers = ISNULL(NoOfOffers, 0) + 1 
                                WHERE StudentID = @StudentID";

                            SqlCommand cmd2 = new SqlCommand(query2, con, transaction);
                            cmd2.Parameters.AddWithValue("@StudentID", hfStudentID.Value);
                            cmd2.ExecuteNonQuery();

                            // Insert into tbl_Placements (if table exists)
                            try
                            {
                                string companyName = lblDriveCompany.Text;
                                string query3 = @"
                                    INSERT INTO tbl_Placements 
                                    (StudentID, CompanyName, Package, PlacementDate) 
                                    VALUES 
                                    (@StudentID, @CompanyName, @Package, GETDATE())";

                                SqlCommand cmd3 = new SqlCommand(query3, con, transaction);
                                cmd3.Parameters.AddWithValue("@StudentID", hfStudentID.Value);
                                cmd3.Parameters.AddWithValue("@CompanyName", companyName);
                                cmd3.Parameters.AddWithValue("@Package", package);
                                cmd3.ExecuteNonQuery();
                            }
                            catch
                            {
                                // tbl_Placements might not exist, continue anyway
                            }

                            transaction.Commit();
                            UpdateSelectionStatus(Convert.ToInt32(hfStudentID.Value), selectedDriveId);

                            ShowMessage("Offer saved successfully! Student has been marked as placed.", false);
                            ClearForm();
                            LoadOffersList();

                            // Clear file upload display
                            lblFileName.Text = "";
                        }
                        else
                        {
                            transaction.Rollback();
                            ShowMessage("This student already has an offer for this drive.", true);
                        }
                    }
                    catch (Exception ex)
                    {
                        transaction.Rollback();
                        throw ex;
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error saving offer: " + ex.Message, true);
            }
        }

        protected void btnUpdate_Click(object sender, EventArgs e)
        {
            try
            {
                int offerId = Convert.ToInt32(hfOfferID.Value);

                // Validate inputs
                if (string.IsNullOrEmpty(txtDesignation.Text.Trim()))
                {
                    ShowMessage("Please enter designation.", true);
                    return;
                }

                decimal package;
                if (!decimal.TryParse(txtPackage.Text, out package))
                {
                    ShowMessage("Please enter a valid package amount.", true);
                    return;
                }

                if (package <= 0)
                {
                    ShowMessage("Package amount must be greater than 0.", true);
                    return;
                }

                string offerLetterPath = "";

                // Handle file upload
                if (fuOfferLetter.HasFile)
                {
                    string fileExtension = Path.GetExtension(fuOfferLetter.FileName).ToLower();
                    if (fileExtension != ".pdf" && fileExtension != ".jpg" && fileExtension != ".jpeg" && fileExtension != ".png")
                    {
                        ShowMessage("Only PDF, JPG, JPEG, and PNG files are allowed.", true);
                        return;
                    }

                    if (fuOfferLetter.PostedFile.ContentLength > 5 * 1024 * 1024)
                    {
                        ShowMessage("File size cannot exceed 5MB.", true);
                        return;
                    }

                    string uploadFolder = Server.MapPath("~/Uploads/OfferLetters/");
                    if (!Directory.Exists(uploadFolder))
                    {
                        Directory.CreateDirectory(uploadFolder);
                    }

                    string fileName = DateTime.Now.ToString("yyyyMMdd_HHmmss_") + Path.GetFileNameWithoutExtension(fuOfferLetter.FileName) + fileExtension;
                    string filePath = Path.Combine(uploadFolder, fileName);
                    fuOfferLetter.SaveAs(filePath);
                    offerLetterPath = "~/Uploads/OfferLetters/" + fileName;
                }

                // Update database
                using (SqlConnection con = new SqlConnection(conStr))
                {
                    string query = @"
                        UPDATE tbl_PlacementOffers 
                        SET Package = @Package, 
                            Designation = @Designation,
                            OfferLetterPath = ISNULL(@OfferLetterPath, OfferLetterPath)
                        WHERE OfferID = @OfferID";

                    SqlCommand cmd = new SqlCommand(query, con);
                    cmd.Parameters.AddWithValue("@OfferID", offerId);
                    cmd.Parameters.AddWithValue("@Package", package);
                    cmd.Parameters.AddWithValue("@Designation", txtDesignation.Text.Trim());
                    cmd.Parameters.AddWithValue("@OfferLetterPath", string.IsNullOrEmpty(offerLetterPath) ? (object)DBNull.Value : offerLetterPath);

                    con.Open();
                    cmd.ExecuteNonQuery();
                    // After cmd.ExecuteNonQuery();
                    UpdateSelectionStatus(Convert.ToInt32(hfStudentID.Value), Convert.ToInt32(hfDriveID.Value));
                    con.Close();

                    ShowMessage("Offer updated successfully!", false);
                    ClearForm();
                    LoadOffersList();
                    ResetEditMode();
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error updating offer: " + ex.Message, true);
            }
        }

        protected void btnCancelEdit_Click(object sender, EventArgs e)
        {
            ResetEditMode();
            ClearForm();
        }

        private void ResetEditMode()
        {
            hfOfferID.Value = "0";
            hfEditMode.Value = "false";
            btnSave.Visible = true;
            btnUpdate.Visible = false;
            btnCancelEdit.Visible = false;
            ddlDrive.Enabled = true;
            lblExistingFile.Text = "";
        }

        private void LoadOfferForEdit(int offerId)
        {
            try
            {
                using (SqlConnection con = new SqlConnection(conStr))
                {
                    string query = @"
                        SELECT po.OfferID, po.DriveID, po.Designation, po.Package, po.OfferLetterPath,
                               d.Company_Name
                        FROM tbl_PlacementOffers po
                        INNER JOIN tbl_Drive d ON po.DriveID = d.DriveId
                        WHERE po.OfferID = @OfferID";

                    SqlCommand cmd = new SqlCommand(query, con);
                    cmd.Parameters.AddWithValue("@OfferID", offerId);

                    con.Open();
                    SqlDataReader reader = cmd.ExecuteReader();

                    if (reader.Read())
                    {
                        hfOfferID.Value = offerId.ToString();
                        hfEditMode.Value = "true";

                        int driveId = Convert.ToInt32(reader["DriveID"]);
                        ddlDrive.SelectedValue = driveId.ToString();
                        ddlDrive.Enabled = false;

                        txtDesignation.Text = reader["Designation"].ToString();
                        txtPackage.Text = reader["Package"].ToString();

                        string offerLetterPath = reader["OfferLetterPath"] != DBNull.Value ? reader["OfferLetterPath"].ToString() : "";
                        if (!string.IsNullOrEmpty(offerLetterPath))
                        {
                            lblExistingFile.Text = "Existing offer letter: " + Path.GetFileName(offerLetterPath);
                        }

                        LoadDriveDetails();

                        btnSave.Visible = false;
                        btnUpdate.Visible = true;
                        btnCancelEdit.Visible = true;
                    }
                    reader.Close();
                    con.Close();
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading offer for edit: " + ex.Message, true);
            }
        }

        private void DeleteOffer(int offerId)
        {
            try
            {
                using (SqlConnection con = new SqlConnection(conStr))
                {
                    string query = "DELETE FROM tbl_PlacementOffers WHERE OfferID = @OfferID";
                    SqlCommand cmd = new SqlCommand(query, con);
                    cmd.Parameters.AddWithValue("@OfferID", offerId);

                    con.Open();
                    int rowsAffected = cmd.ExecuteNonQuery();
                    con.Close();

                    if (rowsAffected > 0)
                    {
                        ShowMessage("Offer deleted successfully!", false);
                        LoadOffersList();

                        // Update NoOfOffers count
                        string updateCountQuery = @"
                            UPDATE tbl_Students 
                            SET NoOfOffers = (SELECT COUNT(*) FROM tbl_PlacementOffers WHERE StudentID = @StudentID)
                            WHERE StudentID = @StudentID";

                        SqlCommand updateCmd = new SqlCommand(updateCountQuery, con);
                        updateCmd.Parameters.AddWithValue("@StudentID", hfStudentID.Value);
                        con.Open();
                        updateCmd.ExecuteNonQuery();
                        con.Close();
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error deleting offer: " + ex.Message, true);
            }
        }

        protected void gvOffers_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "EditOffer")
            {
                int offerId = Convert.ToInt32(e.CommandArgument);
                LoadOfferForEdit(offerId);
            }
            else if (e.CommandName == "DeleteOffer")
            {
                int offerId = Convert.ToInt32(e.CommandArgument);
                DeleteOffer(offerId);
            }
        }

        protected void gvOffers_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvOffers.PageIndex = e.NewPageIndex;
            LoadOffersList();
        }

        private void ClearForm()
        {
            if (ddlDrive.Items.Count > 0 && ddlDrive.Enabled)
                ddlDrive.SelectedIndex = 0;

            txtDesignation.Text = "";
            txtPackage.Text = "";
            txtJoiningDate.Text = "";
            txtRemarks.Text = "";
            lblFileName.Text = "";
            lblExistingFile.Text = "";
            pnlDriveDetails.Visible = false;
        }

        protected void btnCancel_Click(object sender, EventArgs e)
        {
            Response.Redirect("Dashboard.aspx");
        }

        private void ShowMessage(string message, bool isError)
        {
            lblMessage.Text = message;
            pnlMessage.Visible = true;

            if (isError)
            {
                pnlMessage.CssClass = "message-panel message-error";
            }
            else
            {
                pnlMessage.CssClass = "message-panel message-success";
            }

            string script = @"
                <script type='text/javascript'>
                    setTimeout(function() {
                        var msgPanel = document.getElementById('" + pnlMessage.ClientID + @"');
                        if(msgPanel) msgPanel.style.display = 'none';
                    }, 5000);
                </script>";
            ClientScript.RegisterStartupScript(this.GetType(), "HideMessage", script);
        }
        private void UpdateSelectionStatus(int studentId, int driveId)
        {
            try
            {
                using (SqlConnection con = new SqlConnection(conStr))
                {
                    // Update status to "Selected" for all rounds of this student for this drive
                    string query = @"
                UPDATE tbl_RoundSelections 
                SET Status = 'Selected', 
                    Remarks = 'Offer Letter Generated',
                    SelectionDate = GETDATE()
                WHERE StudentID = @StudentID 
                  AND DriveID = @DriveID 
                  AND IsSelected = 1";

                    SqlCommand cmd = new SqlCommand(query, con);
                    cmd.Parameters.AddWithValue("@StudentID", studentId);
                    cmd.Parameters.AddWithValue("@DriveID", driveId);

                    con.Open();
                    cmd.ExecuteNonQuery();
                    con.Close();
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Error updating status: " + ex.Message);
            }
        }
    }
}
