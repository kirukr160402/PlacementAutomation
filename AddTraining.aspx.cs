using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;
using System.Text;
using System.Configuration;
using System.Web.UI;
using System.Web;

namespace Placement_Automation
{
    public partial class AddTraining : System.Web.UI.Page
    {
        private string connectionString = ConfigurationManager.ConnectionStrings["PlacementConnectionString"].ConnectionString;

        // Property to store attendance list in session
        private DataTable AttendanceList
        {
            get
            {
                if (Session["AttendanceList"] == null)
                {
                    DataTable dt = new DataTable();
                    dt.Columns.Add("StudentID", typeof(int));
                    dt.Columns.Add("Roll_No", typeof(string));
                    dt.Columns.Add("Register_No", typeof(string));
                    dt.Columns.Add("FullName", typeof(string));
                    dt.Columns.Add("Course", typeof(string));
                    dt.Columns.Add("Department", typeof(string));
                    dt.Columns.Add("Year", typeof(string));
                    dt.Columns.Add("Batch", typeof(string));
                    Session["AttendanceList"] = dt;
                }
                return (DataTable)Session["AttendanceList"];
            }
            set
            {
                Session["AttendanceList"] = value;
            }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadSemesterDropDown();
                LoadFilterSemesterDropDown();
                LoadAcademicYearDropDown();
                LoadAvailableStudents();
                ClearForm();

                // Set default active tab to Add Training
                hfActiveTab.Value = "add";
            }
            else
            {
                // On postback, restore the active tab
                string activeTab = hfActiveTab.Value;
                if (!string.IsNullOrEmpty(activeTab) && activeTab == "view")
                {
                    // Register script to restore the View tab after postback
                    string script = "switchTab('view');";
                    ClientScript.RegisterStartupScript(this.GetType(), "RestoreTab", script, true);
                }
            }
        }

        private void LoadSemesterDropDown()
        {
            ddlSemester.Items.Clear();
            ddlSemester.Items.Add(new ListItem("-- Select Semester --", ""));
            for (int i = 1; i <= 6; i++)
            {
                ddlSemester.Items.Add(new ListItem(i.ToString(), i.ToString()));
            }
        }

        private void LoadFilterSemesterDropDown()
        {
            ddlFilterSemester.Items.Clear();
            ddlFilterSemester.Items.Add(new ListItem("-- Select Semester --", ""));
            for (int i = 1; i <= 6; i++)
            {
                ddlFilterSemester.Items.Add(new ListItem(i.ToString(), i.ToString()));
            }
        }

        private void LoadAcademicYearDropDown()
        {
            ddlAcademicYear.Items.Clear();
            ddlFilterAcademicYear.Items.Clear();

            ddlAcademicYear.Items.Add(new ListItem("-- Select Academic Year --", ""));
            ddlFilterAcademicYear.Items.Add(new ListItem("-- Select Academic Year --", ""));

            int currentYear = DateTime.Now.Year;
            for (int i = 0; i < 5; i++)
            {
                string academicYear = (currentYear + i).ToString() + "-" + (currentYear + i + 1).ToString();
                ddlAcademicYear.Items.Add(new ListItem(academicYear, academicYear));
                ddlFilterAcademicYear.Items.Add(new ListItem(academicYear, academicYear));
            }
        }

        private void LoadAvailableStudents()
        {
            string query = @"SELECT StudentID, Register_No, Roll_No, FullName, Course, Department, Year, Batch 
                            FROM tbl_Students 
                            ORDER BY FullName";

            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                using (SqlDataAdapter da = new SqlDataAdapter(query, conn))
                {
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    ViewState["AllStudents"] = dt;
                    gvAvailableStudents.DataSource = dt;
                    gvAvailableStudents.DataBind();
                }
            }
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            string searchTerm = txtSearchStudent.Text.Trim();

            if (string.IsNullOrEmpty(searchTerm))
            {
                LoadAvailableStudents();
                return;
            }

            DataTable allStudents = (DataTable)ViewState["AllStudents"];
            if (allStudents != null)
            {
                DataRow[] filteredRows = allStudents.Select(
                    string.Format("FullName LIKE '%{0}%' OR Roll_No LIKE '%{0}%' OR Register_No LIKE '%{0}%'",
                    searchTerm.Replace("'", "''")));

                DataTable filteredTable = allStudents.Clone();
                foreach (DataRow row in filteredRows)
                {
                    filteredTable.ImportRow(row);
                }

                gvAvailableStudents.DataSource = filteredTable;
                gvAvailableStudents.DataBind();
            }
        }

        protected void btnResetSearch_Click(object sender, EventArgs e)
        {
            txtSearchStudent.Text = "";
            LoadAvailableStudents();
        }

        protected void gvAvailableStudents_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvAvailableStudents.PageIndex = e.NewPageIndex;
            LoadAvailableStudents();
        }

        protected void btnAddSelected_Click(object sender, EventArgs e)
        {
            DataTable dt = AttendanceList;
            int addedCount = 0;

            foreach (GridViewRow row in gvAvailableStudents.Rows)
            {
                CheckBox chkSelect = (CheckBox)row.FindControl("chkSelectStudent");
                if (chkSelect != null && chkSelect.Checked)
                {
                    int studentId = Convert.ToInt32(gvAvailableStudents.DataKeys[row.RowIndex].Value);

                    // Check if student already exists
                    bool exists = false;
                    foreach (DataRow existingRow in dt.Rows)
                    {
                        if (Convert.ToInt32(existingRow["StudentID"]) == studentId)
                        {
                            exists = true;
                            break;
                        }
                    }

                    if (!exists)
                    {
                        DataRow newRow = dt.NewRow();
                        newRow["StudentID"] = studentId;
                        newRow["Roll_No"] = gvAvailableStudents.Rows[row.RowIndex].Cells[1].Text;
                        newRow["Register_No"] = gvAvailableStudents.Rows[row.RowIndex].Cells[2].Text;
                        newRow["FullName"] = gvAvailableStudents.Rows[row.RowIndex].Cells[3].Text;
                        newRow["Course"] = gvAvailableStudents.Rows[row.RowIndex].Cells[4].Text;
                        newRow["Department"] = gvAvailableStudents.Rows[row.RowIndex].Cells[5].Text;
                        newRow["Year"] = gvAvailableStudents.Rows[row.RowIndex].Cells[6].Text;
                        newRow["Batch"] = gvAvailableStudents.Rows[row.RowIndex].Cells[7].Text;
                        dt.Rows.Add(newRow);
                        addedCount++;
                    }
                }
            }

            AttendanceList = dt;
            UpdateBeneficiariesCount();
            BindAttendanceGrid();

            if (addedCount > 0)
            {
                ShowDialog("Success", string.Format("{0} student(s) added to the list!", addedCount), "success");
            }
            else if (addedCount == 0)
            {
                ShowDialog("Info", "No new students were added. Either no students were selected or they are already in the list.", "info");
            }
        }

        protected void ddlFilter_SelectedIndexChanged(object sender, EventArgs e)
        {
            string academicYear = ddlFilterAcademicYear.SelectedValue;
            string semester = ddlFilterSemester.SelectedValue;

            if (!string.IsNullOrEmpty(academicYear) && !string.IsNullOrEmpty(semester))
            {
                LoadExistingTrainings(academicYear, semester);
            }

            // Ensure we stay on the View Trainings tab
            hfActiveTab.Value = "view";
        }

        private void LoadExistingTrainings(string academicYear, string semester)
        {
            DataTable dt = new DataTable();

            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                string query = @"SELECT SessionID, Training_Title, Resource_Person, 
                                [From], [To], 
                                Venue, No_Of_Beneficiaries 
                               FROM tbl_TrainingSessions 
                               WHERE Academic_Year = @AcademicYear AND Semester = @Semester 
                               ORDER BY [From] DESC";

                using (SqlCommand cmd = new SqlCommand(query, conn))
                {
                    cmd.Parameters.AddWithValue("@AcademicYear", academicYear);
                    cmd.Parameters.AddWithValue("@Semester", Convert.ToInt32(semester));

                    using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                    {
                        da.Fill(dt);
                    }
                }
            }

            gvExistingTrainings.DataSource = dt;
            gvExistingTrainings.DataBind();
        }

        protected void gvExistingTrainings_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvExistingTrainings.PageIndex = e.NewPageIndex;
            string academicYear = ddlFilterAcademicYear.SelectedValue;
            string semester = ddlFilterSemester.SelectedValue;
            if (!string.IsNullOrEmpty(academicYear) && !string.IsNullOrEmpty(semester))
            {
                LoadExistingTrainings(academicYear, semester);
            }

            // Keep the tab on View
            hfActiveTab.Value = "view";
        }

        protected void gvExistingTrainings_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "ViewStudents")
            {
                int sessionId = Convert.ToInt32(e.CommandArgument);
                Response.Redirect("ViewTrainingStudents.aspx?SessionID=" + sessionId);
            }
        }

        private void ShowStudentListForTraining(int sessionId)
        {
            DataTable dtStudents = new DataTable();

            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                string query = @"SELECT 
                    s.Register_No, 
                    s.Roll_No, 
                    s.FullName, 
                    s.Course, 
                    s.Department, 
                    s.Year, 
                    s.Batch
                FROM tbl_TrainingAttendance ta
                INNER JOIN tbl_Students s ON ta.StudentID = s.StudentID
                WHERE ta.SessionID = @SessionID
                ORDER BY s.FullName";

                using (SqlCommand cmd = new SqlCommand(query, conn))
                {
                    cmd.Parameters.AddWithValue("@SessionID", sessionId);
                    conn.Open();

                    using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                    {
                        da.Fill(dtStudents);
                    }
                }
            }

            // Add serial number column
            dtStudents.Columns.Add("SNo", typeof(int));
            for (int i = 0; i < dtStudents.Rows.Count; i++)
            {
                dtStudents.Rows[i]["SNo"] = i + 1;
            }

            string trainingTitle = "";
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                string query = "SELECT Training_Title FROM tbl_TrainingSessions WHERE SessionID = @SessionID";
                using (SqlCommand cmd = new SqlCommand(query, conn))
                {
                    cmd.Parameters.AddWithValue("@SessionID", sessionId);
                    conn.Open();
                    object result = cmd.ExecuteScalar();
                    if (result != null)
                    {
                        trainingTitle = result.ToString();
                    }
                }
            }

            gvPopupStudents.DataSource = dtStudents;
            gvPopupStudents.DataBind();

            string script = "showStudentListDialog('📚 " + trainingTitle.Replace("'", "\\'") + " - Beneficiaries');";
            ClientScript.RegisterStartupScript(this.GetType(), "ShowStudentList", script, true);
        }
        protected void gvAttendance_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "RemoveStudent")
            {
                int studentId = Convert.ToInt32(e.CommandArgument);

                DataTable dt = AttendanceList;
                DataRow[] rows = dt.Select("StudentID = " + studentId);

                foreach (DataRow row in rows)
                {
                    dt.Rows.Remove(row);
                }

                AttendanceList = dt;
                BindAttendanceGrid();

                ShowDialog("Success", "Student removed from list!", "success");
            }
        }

        protected void btnSaveTraining_Click(object sender, EventArgs e)
        {
            Page.Validate("SaveTraining");

            if (Page.IsValid)
            {
                if (ValidateForm())
                {
                    int sessionId = SaveTrainingSession();

                    if (sessionId > 0)
                    {
                        SaveAttendance(sessionId);
                        ClearForm();

                        if (!string.IsNullOrEmpty(ddlFilterAcademicYear.SelectedValue) &&
                            !string.IsNullOrEmpty(ddlFilterSemester.SelectedValue))
                        {
                            LoadExistingTrainings(ddlFilterAcademicYear.SelectedValue, ddlFilterSemester.SelectedValue);
                        }

                        ShowDialog("Success", "Training session saved successfully!", "success");
                    }
                }
            }
        }

        protected void cvBeneficiaries_ServerValidate(object source, ServerValidateEventArgs args)
        {
            args.IsValid = AttendanceList.Rows.Count > 0;
        }

        private bool ValidateForm()
        {
            bool isValid = true;
            StringBuilder errors = new StringBuilder();

            if (string.IsNullOrEmpty(txtTrainingTitle.Text))
            {
                errors.AppendLine("- Please enter Training Title");
                isValid = false;
            }
            if (string.IsNullOrEmpty(txtResourcePerson.Text))
            {
                errors.AppendLine("- Please enter Resource Person");
                isValid = false;
            }
            if (string.IsNullOrEmpty(txtFromDate.Text))
            {
                errors.AppendLine("- Please select From Date");
                isValid = false;
            }
            if (string.IsNullOrEmpty(txtToDate.Text))
            {
                errors.AppendLine("- Please select To Date");
                isValid = false;
            }
            if (string.IsNullOrEmpty(ddlAcademicYear.SelectedValue) || ddlAcademicYear.SelectedValue == "-- Select Academic Year --")
            {
                errors.AppendLine("- Please select Academic Year");
                isValid = false;
            }
            if (string.IsNullOrEmpty(ddlSemester.SelectedValue) || ddlSemester.SelectedValue == "-- Select Semester --")
            {
                errors.AppendLine("- Please select Semester");
                isValid = false;
            }
            if (string.IsNullOrEmpty(txtVenue.Text))
            {
                errors.AppendLine("- Please enter Venue");
                isValid = false;
            }
            if (AttendanceList.Rows.Count == 0)
            {
                errors.AppendLine("- Please select at least one student");
                isValid = false;
            }

            if (!isValid)
            {
                string errorMessage = errors.ToString().Replace("\r\n", "<br/>").Replace("\n", "<br/>");
                ShowDialog("Validation Error", errorMessage, "error");
            }

            return isValid;
        }

        private void ShowDialog(string title, string message, string type)
        {
            string icon = "";
            string buttonClass = "dialog-btn-primary";

            switch (type.ToLower())
            {
                case "success":
                    icon = "✅";
                    buttonClass = "dialog-btn-success";
                    break;
                case "error":
                    icon = "❌";
                    break;
                case "info":
                    icon = "ℹ️";
                    break;
                default:
                    icon = "ℹ️";
                    break;
            }

            string safeMessage = message.Replace("'", "\\'").Replace("\r", "").Replace("\n", "<br/>");

            string script = @"
            <script type='text/javascript'>
                (function() {
                    var dialog = document.getElementById('simpleDialog');
                    if (dialog) {
                        document.getElementById('dialogIcon').innerHTML = '" + icon + @"';
                        document.getElementById('dialogTitle').innerHTML = '" + title + @"';
                        document.getElementById('dialogMessage').innerHTML = '" + safeMessage + @"';
                        var okBtn = document.getElementById('dialogOkBtn');
                        if (okBtn) {
                            okBtn.className = 'dialog-btn " + buttonClass + @"';
                            okBtn.innerHTML = 'OK';
                        }
                        dialog.style.display = 'flex';
                    }
                })();
            </script>";

            ClientScript.RegisterStartupScript(this.GetType(), "ShowDialog_" + DateTime.Now.Ticks.ToString(), script);
        }

        private int SaveTrainingSession()
        {
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                string query = @"INSERT INTO tbl_TrainingSessions 
                               (Training_Title, Resource_Person, [From], [To], Academic_Year, Semester, Venue, No_Of_Beneficiaries, CreatedDate) 
                               VALUES 
                               (@Title, @ResourcePerson, @FromDate, @ToDate, @AcademicYear, @Semester, @Venue, @Beneficiaries, GETDATE());
                               SELECT SCOPE_IDENTITY();";

                using (SqlCommand cmd = new SqlCommand(query, conn))
                {
                    cmd.Parameters.AddWithValue("@Title", txtTrainingTitle.Text);
                    cmd.Parameters.AddWithValue("@ResourcePerson", txtResourcePerson.Text);
                    cmd.Parameters.AddWithValue("@FromDate", Convert.ToDateTime(txtFromDate.Text));
                    cmd.Parameters.AddWithValue("@ToDate", Convert.ToDateTime(txtToDate.Text));
                    cmd.Parameters.AddWithValue("@AcademicYear", ddlAcademicYear.SelectedValue);
                    cmd.Parameters.AddWithValue("@Semester", Convert.ToInt32(ddlSemester.SelectedValue));
                    cmd.Parameters.AddWithValue("@Venue", txtVenue.Text);
                    cmd.Parameters.AddWithValue("@Beneficiaries", AttendanceList.Rows.Count);

                    conn.Open();
                    int sessionId = Convert.ToInt32(cmd.ExecuteScalar());
                    return sessionId;
                }
            }
        }

        private void SaveAttendance(int sessionId)
        {
            DataTable dt = AttendanceList;

            if (dt.Rows.Count > 0)
            {
                using (SqlConnection conn = new SqlConnection(connectionString))
                {
                    conn.Open();

                    foreach (DataRow row in dt.Rows)
                    {
                        string query = @"INSERT INTO tbl_TrainingAttendance 
                                       (SessionID, StudentID, AttendanceDate, CreatedDate) 
                                       VALUES 
                                       (@SessionID, @StudentID, GETDATE(), GETDATE())";

                        using (SqlCommand cmd = new SqlCommand(query, conn))
                        {
                            cmd.Parameters.AddWithValue("@SessionID", sessionId);
                            cmd.Parameters.AddWithValue("@StudentID", Convert.ToInt32(row["StudentID"]));
                            cmd.ExecuteNonQuery();
                        }
                    }
                }
            }
        }

        protected void btnClear_Click(object sender, EventArgs e)
        {
            ClearForm();
        }

        private void ClearForm()
        {
            txtTrainingTitle.Text = "";
            txtResourcePerson.Text = "";
            txtFromDate.Text = "";
            txtToDate.Text = "";

            if (ddlAcademicYear.Items.Count > 0)
                ddlAcademicYear.SelectedIndex = 0;

            if (ddlSemester.Items.Count > 0)
                ddlSemester.SelectedIndex = 0;

            txtVenue.Text = "";

            AttendanceList = null;
            BindAttendanceGrid();

            lblBeneficiaries.Text = "0";
            hdnBeneficiaries.Value = "0";
            lblAttendanceCount.Text = "0";

            txtSearchStudent.Text = "";
            LoadAvailableStudents();
        }

        private void UpdateBeneficiariesCount()
        {
            int count = AttendanceList.Rows.Count;
            lblBeneficiaries.Text = count.ToString();
            hdnBeneficiaries.Value = count.ToString();
            lblAttendanceCount.Text = count.ToString();
        }

        private void BindAttendanceGrid()
        {
            gvAttendance.DataSource = AttendanceList;
            gvAttendance.DataBind();
            UpdateBeneficiariesCount();
        }
    }
}