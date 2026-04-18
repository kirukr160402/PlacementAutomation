using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Collections.Generic;
using System.Text;

namespace Placement_Automation
{
    public partial class Reports : System.Web.UI.Page
    {
        string conStr = ConfigurationManager.ConnectionStrings["PlacementConnectionString"].ConnectionString;
        private string currentReport = "Dept";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserId"] == null)
            {
                Response.Redirect("Login.aspx");
                return;
            }

            // Check if user is Admin (Role ID = 1)
            if (Session["UserRole"] != null && Convert.ToInt32(Session["UserRole"]) != 1)
            {
                Response.Redirect("Unauthorized.aspx");
                return;
            }

            if (!IsPostBack)
            {
                LoadSummaryData();
                LoadDepartmentReport();
                SetActiveTab("Dept");
            }
        }

        private void LoadSummaryData()
        {
            try
            {
                using (SqlConnection con = new SqlConnection(conStr))
                {
                    con.Open();

                    // Get total students count
                    string studentQuery = "SELECT COUNT(*) FROM tbl_Students";
                    SqlCommand studentCmd = new SqlCommand(studentQuery, con);
                    int totalStudents = Convert.ToInt32(studentCmd.ExecuteScalar());
                    lblTotalStudents.Text = totalStudents.ToString();

                    // Get all placements - Package is already decimal, so direct access
                    string placementQuery = "SELECT StudentID, Package FROM tbl_Placements WHERE Package > 0";
                    SqlCommand placementCmd = new SqlCommand(placementQuery, con);
                    SqlDataReader placementReader = placementCmd.ExecuteReader();

                    Dictionary<int, List<decimal>> studentPackages = new Dictionary<int, List<decimal>>();
                    List<decimal> allPackages = new List<decimal>();
                    int totalOffers = 0;

                    while (placementReader.Read())
                    {
                        int studentId = Convert.ToInt32(placementReader["StudentID"]);
                        decimal packageValue = Convert.ToDecimal(placementReader["Package"]);

                        if (packageValue > 0)
                        {
                            totalOffers++;
                            allPackages.Add(packageValue);

                            if (!studentPackages.ContainsKey(studentId))
                                studentPackages[studentId] = new List<decimal>();

                            studentPackages[studentId].Add(packageValue);
                        }
                    }
                    placementReader.Close();
                    con.Close();

                    // Total placed = number of unique students with placements
                    int totalPlaced = studentPackages.Count;
                    lblTotalPlaced.Text = totalPlaced.ToString();

                    // Placement Rate
                    if (totalStudents > 0)
                    {
                        double rate = (double)totalPlaced / totalStudents * 100;
                        lblPlacementRate.Text = rate.ToString("F1") + "%";
                    }
                    else
                    {
                        lblPlacementRate.Text = "0%";
                    }

                    // Calculate Average Package and Highest Package
                    decimal avgPackage = 0;
                    decimal highestPackage = 0;

                    if (allPackages.Count > 0)
                    {
                        decimal totalPackageSum = 0;
                        foreach (decimal pkg in allPackages)
                        {
                            totalPackageSum += pkg;
                            if (pkg > highestPackage)
                                highestPackage = pkg;
                        }
                        avgPackage = totalPackageSum / allPackages.Count;
                    }

                    lblAvgPackage.Text = avgPackage.ToString("F2") + " LPA";
                    lblHighestPackage.Text = highestPackage.ToString("F2") + " LPA";

                    // Total Offers
                    lblTotalOffers.Text = totalOffers.ToString();

                    // Students with Multiple Offers
                    int multiOffers = 0;
                    foreach (var student in studentPackages)
                    {
                        if (student.Value.Count > 1)
                            multiOffers++;
                    }
                    lblMultiOffers.Text = multiOffers.ToString();
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading summary: " + ex.Message, true);
            }
        }

        private void LoadDepartmentReport()
        {
            try
            {
                using (SqlConnection con = new SqlConnection(conStr))
                {
                    con.Open();

                    // Get all students with their departments
                    string studentQuery = "SELECT StudentId, Department FROM tbl_Students WHERE Department IS NOT NULL AND Department != ''";
                    SqlCommand studentCmd = new SqlCommand(studentQuery, con);
                    SqlDataReader studentReader = studentCmd.ExecuteReader();

                    Dictionary<int, string> studentDepts = new Dictionary<int, string>();
                    Dictionary<string, List<int>> deptStudents = new Dictionary<string, List<int>>();

                    while (studentReader.Read())
                    {
                        int studentId = Convert.ToInt32(studentReader["StudentId"]);
                        string dept = studentReader["Department"].ToString();

                        if (!string.IsNullOrEmpty(dept))
                        {
                            studentDepts[studentId] = dept;

                            if (!deptStudents.ContainsKey(dept))
                                deptStudents[dept] = new List<int>();

                            deptStudents[dept].Add(studentId);
                        }
                    }
                    studentReader.Close();

                    // Get placements - Package is decimal
                    string placementQuery = "SELECT StudentID, Package FROM tbl_Placements WHERE Package > 0";
                    SqlCommand placementCmd = new SqlCommand(placementQuery, con);
                    SqlDataReader placementReader = placementCmd.ExecuteReader();

                    // Track placed students and their packages
                    HashSet<int> placedStudents = new HashSet<int>();
                    Dictionary<int, List<decimal>> studentPackages = new Dictionary<int, List<decimal>>();

                    while (placementReader.Read())
                    {
                        int studentId = Convert.ToInt32(placementReader["StudentID"]);
                        decimal packageValue = Convert.ToDecimal(placementReader["Package"]);

                        if (packageValue > 0)
                        {
                            placedStudents.Add(studentId);

                            if (!studentPackages.ContainsKey(studentId))
                                studentPackages[studentId] = new List<decimal>();

                            studentPackages[studentId].Add(packageValue);
                        }
                    }
                    placementReader.Close();
                    con.Close();

                    // Create department report
                    DataTable reportTable = new DataTable();
                    reportTable.Columns.Add("Department", typeof(string));
                    reportTable.Columns.Add("TotalStudents", typeof(int));
                    reportTable.Columns.Add("Placed", typeof(int));
                    reportTable.Columns.Add("PlacementRate", typeof(decimal));
                    reportTable.Columns.Add("AvgPackage", typeof(decimal));
                    reportTable.Columns.Add("MaxPackage", typeof(decimal));
                    reportTable.Columns.Add("TotalOffers", typeof(int));

                    foreach (string dept in deptStudents.Keys)
                    {
                        List<int> studentsInDept = deptStudents[dept];
                        int totalStudents = studentsInDept.Count;

                        // Count placed students in this department
                        int placed = 0;
                        List<decimal> deptPackages = new List<decimal>();

                        foreach (int studentId in studentsInDept)
                        {
                            if (placedStudents.Contains(studentId))
                            {
                                placed++;
                                if (studentPackages.ContainsKey(studentId))
                                {
                                    deptPackages.AddRange(studentPackages[studentId]);
                                }
                            }
                        }

                        decimal placementRate = totalStudents > 0 ? (decimal)placed / totalStudents * 100 : 0;

                        // Calculate package statistics
                        decimal totalPackage = 0;
                        decimal maxPackage = 0;
                        int packageCount = deptPackages.Count;

                        foreach (decimal pkg in deptPackages)
                        {
                            totalPackage += pkg;
                            if (pkg > maxPackage)
                                maxPackage = pkg;
                        }

                        decimal avgPackage = packageCount > 0 ? totalPackage / packageCount : 0;
                        int totalOffers = packageCount;

                        reportTable.Rows.Add(dept, totalStudents, placed, placementRate, avgPackage, maxPackage, totalOffers);
                    }

                    gvDeptReport.DataSource = reportTable;
                    gvDeptReport.DataBind();
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading department report: " + ex.Message, true);
            }
        }

        private void LoadYearReport()
        {
            try
            {
                using (SqlConnection con = new SqlConnection(conStr))
                {
                    con.Open();

                    // Get all students with their batches
                    string studentQuery = "SELECT StudentId, Batch FROM tbl_Students WHERE Batch IS NOT NULL AND Batch != ''";
                    SqlCommand studentCmd = new SqlCommand(studentQuery, con);
                    SqlDataReader studentReader = studentCmd.ExecuteReader();

                    Dictionary<int, string> studentBatches = new Dictionary<int, string>();
                    Dictionary<string, List<int>> batchStudents = new Dictionary<string, List<int>>();

                    while (studentReader.Read())
                    {
                        int studentId = Convert.ToInt32(studentReader["StudentId"]);
                        string batch = studentReader["Batch"].ToString();

                        if (!string.IsNullOrEmpty(batch))
                        {
                            studentBatches[studentId] = batch;

                            if (!batchStudents.ContainsKey(batch))
                                batchStudents[batch] = new List<int>();

                            batchStudents[batch].Add(studentId);
                        }
                    }
                    studentReader.Close();

                    // Get placements
                    string placementQuery = "SELECT StudentID, Package, CompanyName FROM tbl_Placements WHERE Package > 0";
                    SqlCommand placementCmd = new SqlCommand(placementQuery, con);
                    SqlDataReader placementReader = placementCmd.ExecuteReader();

                    // Track placed students and their packages
                    HashSet<int> placedStudents = new HashSet<int>();
                    Dictionary<int, List<PlacementInfo>> studentPlacements = new Dictionary<int, List<PlacementInfo>>();

                    while (placementReader.Read())
                    {
                        int studentId = Convert.ToInt32(placementReader["StudentID"]);
                        decimal packageValue = Convert.ToDecimal(placementReader["Package"]);
                        string companyName = placementReader["CompanyName"] != DBNull.Value ? placementReader["CompanyName"].ToString() : "";

                        if (packageValue > 0 && !string.IsNullOrEmpty(companyName))
                        {
                            placedStudents.Add(studentId);

                            if (!studentPlacements.ContainsKey(studentId))
                                studentPlacements[studentId] = new List<PlacementInfo>();

                            studentPlacements[studentId].Add(new PlacementInfo
                            {
                                Package = packageValue,
                                CompanyName = companyName
                            });
                        }
                    }
                    placementReader.Close();
                    con.Close();

                    // Create year report
                    DataTable reportTable = new DataTable();
                    reportTable.Columns.Add("Year", typeof(string));
                    reportTable.Columns.Add("TotalStudents", typeof(int));
                    reportTable.Columns.Add("Placed", typeof(int));
                    reportTable.Columns.Add("PlacementRate", typeof(decimal));
                    reportTable.Columns.Add("AvgPackage", typeof(decimal));
                    reportTable.Columns.Add("MaxPackage", typeof(decimal));
                    reportTable.Columns.Add("CompaniesVisited", typeof(int));
                    reportTable.Columns.Add("StudentsWith1Offer", typeof(int));
                    reportTable.Columns.Add("StudentsWith2Offers", typeof(int));
                    reportTable.Columns.Add("StudentsWith3Offers", typeof(int));
                    reportTable.Columns.Add("StudentsWith4PlusOffers", typeof(int));

                    List<string> years = new List<string>(batchStudents.Keys);
                    years.Sort();
                    years.Reverse();

                    foreach (string year in years)
                    {
                        List<int> studentsInYear = batchStudents[year];
                        int totalStudents = studentsInYear.Count;

                        // Count placed students in this year
                        int placed = 0;
                        List<decimal> yearPackages = new List<decimal>();
                        HashSet<string> companiesVisited = new HashSet<string>(StringComparer.OrdinalIgnoreCase);

                        // Track offers per student for this year
                        Dictionary<int, int> offersPerStudent = new Dictionary<int, int>();

                        foreach (int studentId in studentsInYear)
                        {
                            if (placedStudents.Contains(studentId) && studentPlacements.ContainsKey(studentId))
                            {
                                placed++;
                                int offerCount = studentPlacements[studentId].Count;

                                foreach (var placement in studentPlacements[studentId])
                                {
                                    if (placement.Package > 0)
                                    {
                                        yearPackages.Add(placement.Package);
                                        if (!string.IsNullOrEmpty(placement.CompanyName))
                                            companiesVisited.Add(placement.CompanyName);
                                    }
                                }

                                // Store offer count for this student
                                if (offerCount > 0)
                                    offersPerStudent[studentId] = offerCount;
                            }
                        }

                        // Calculate offer statistics
                        int studentsWith1Offer = 0;
                        int studentsWith2Offers = 0;
                        int studentsWith3Offers = 0;
                        int studentsWith4PlusOffers = 0;

                        foreach (var offerCount in offersPerStudent.Values)
                        {
                            switch (offerCount)
                            {
                                case 1:
                                    studentsWith1Offer++;
                                    break;
                                case 2:
                                    studentsWith2Offers++;
                                    break;
                                case 3:
                                    studentsWith3Offers++;
                                    break;
                                default:
                                    if (offerCount >= 4)
                                        studentsWith4PlusOffers++;
                                    break;
                            }
                        }

                        decimal placementRate = totalStudents > 0 ? (decimal)placed / totalStudents * 100 : 0;

                        // Calculate package statistics
                        decimal totalPackage = 0;
                        decimal maxPackage = 0;
                        int packageCount = yearPackages.Count;

                        foreach (decimal pkg in yearPackages)
                        {
                            totalPackage += pkg;
                            if (pkg > maxPackage)
                                maxPackage = pkg;
                        }

                        decimal avgPackage = packageCount > 0 ? totalPackage / packageCount : 0;
                        int companiesCount = companiesVisited.Count;

                        reportTable.Rows.Add(year, totalStudents, placed, placementRate, avgPackage, maxPackage,
                            companiesCount, studentsWith1Offer, studentsWith2Offers, studentsWith3Offers, studentsWith4PlusOffers);
                    }

                    // Bind the data
                    gvYearReport.DataSource = reportTable;
                    gvYearReport.DataBind();

                    // Set best year stats
                    if (reportTable.Rows.Count > 0)
                    {
                        decimal maxRate = -1;
                        DataRow bestRow = null;

                        foreach (DataRow row in reportTable.Rows)
                        {
                            decimal rate = Convert.ToDecimal(row["PlacementRate"]);
                            if (rate > maxRate)
                            {
                                maxRate = rate;
                                bestRow = row;
                            }
                        }

                        if (bestRow != null)
                        {
                            lblBestYear.Text = bestRow["Year"].ToString();
                            decimal avgPackage = Convert.ToDecimal(bestRow["AvgPackage"]);
                            lblYearAvg.Text = avgPackage.ToString("F2") + " LPA";
                        }

                        // Calculate growth
                        if (reportTable.Rows.Count > 1)
                        {
                            double currentRate = Convert.ToDouble(reportTable.Rows[0]["PlacementRate"]);
                            double previousRate = Convert.ToDouble(reportTable.Rows[1]["PlacementRate"]);
                            double growth = previousRate > 0 ? ((currentRate - previousRate) / previousRate) * 100 : 0;
                            lblYearGrowth.Text = (growth > 0 ? "+" : "") + growth.ToString("F1") + "%";
                        }
                        else
                        {
                            lblYearGrowth.Text = "0%";
                        }
                    }
                    else
                    {
                        lblBestYear.Text = "N/A";
                        lblYearAvg.Text = "0.00 LPA";
                        lblYearGrowth.Text = "0%";
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading year report: " + ex.Message, true);
            }
        }

        private void LoadCompanyReport()
        {
            try
            {
                using (SqlConnection con = new SqlConnection(conStr))
                {
                    con.Open();

                    // Get all drives
                    string driveQuery = "SELECT DriveId, Company_Name, Sector, Date, Package FROM tbl_Drive WHERE Company_Name IS NOT NULL";
                    SqlCommand driveCmd = new SqlCommand(driveQuery, con);
                    SqlDataReader driveReader = driveCmd.ExecuteReader();

                    List<DriveInfo> drives = new List<DriveInfo>();

                    while (driveReader.Read())
                    {
                        DriveInfo drive = new DriveInfo();
                        drive.CompanyName = driveReader["Company_Name"].ToString();
                        drive.Sector = driveReader["Sector"] != DBNull.Value ? driveReader["Sector"].ToString() : "IT";
                        drive.PackageOffered = driveReader["Package"] != DBNull.Value ? Convert.ToDecimal(driveReader["Package"]) : 0;

                        string dateString = driveReader["Date"] != DBNull.Value ? driveReader["Date"].ToString() : "";
                        DateTime tempDate;
                        if (DateTime.TryParse(dateString, out tempDate))
                        {
                            drive.DriveDate = tempDate;
                        }

                        drives.Add(drive);
                    }
                    driveReader.Close();

                    // Get all placements grouped by company
                    string placementQuery = "SELECT CompanyName, Package FROM tbl_Placements WHERE Package > 0 AND CompanyName IS NOT NULL";
                    SqlCommand placementCmd = new SqlCommand(placementQuery, con);
                    SqlDataReader placementReader = placementCmd.ExecuteReader();

                    Dictionary<string, List<decimal>> companyPackages = new Dictionary<string, List<decimal>>();

                    while (placementReader.Read())
                    {
                        string company = placementReader["CompanyName"].ToString();
                        decimal packageValue = Convert.ToDecimal(placementReader["Package"]);

                        if (packageValue > 0)
                        {
                            if (!companyPackages.ContainsKey(company))
                                companyPackages[company] = new List<decimal>();

                            companyPackages[company].Add(packageValue);
                        }
                    }
                    placementReader.Close();
                    con.Close();

                    // Create company report
                    DataTable reportTable = new DataTable();
                    reportTable.Columns.Add("CompanyName", typeof(string));
                    reportTable.Columns.Add("Sector", typeof(string));
                    reportTable.Columns.Add("StudentsHired", typeof(int));
                    reportTable.Columns.Add("AvgPackage", typeof(decimal));
                    reportTable.Columns.Add("MaxPackage", typeof(decimal));
                    reportTable.Columns.Add("DriveDate", typeof(DateTime));

                    foreach (DriveInfo drive in drives)
                    {
                        if (companyPackages.ContainsKey(drive.CompanyName))
                        {
                            List<decimal> packages = companyPackages[drive.CompanyName];

                            decimal totalPackage = 0;
                            decimal maxPackage = 0;

                            foreach (decimal pkg in packages)
                            {
                                totalPackage += pkg;
                                if (pkg > maxPackage)
                                    maxPackage = pkg;
                            }

                            decimal avgPackage = packages.Count > 0 ? totalPackage / packages.Count : 0;

                            reportTable.Rows.Add(
                                drive.CompanyName,
                                drive.Sector,
                                packages.Count,
                                avgPackage,
                                maxPackage,
                                drive.DriveDate
                            );
                        }
                    }

                    gvCompanyReport.DataSource = reportTable;
                    gvCompanyReport.DataBind();

                    // Set top stats
                    if (reportTable.Rows.Count > 0)
                    {
                        int maxHired = 0;
                        string topRecruiter = "N/A";
                        decimal highestPackage = 0;

                        foreach (DataRow row in reportTable.Rows)
                        {
                            int hired = Convert.ToInt32(row["StudentsHired"]);
                            decimal maxPkg = Convert.ToDecimal(row["MaxPackage"]);

                            if (hired > maxHired)
                            {
                                maxHired = hired;
                                topRecruiter = row["CompanyName"].ToString();
                            }

                            if (maxPkg > highestPackage)
                                highestPackage = maxPkg;
                        }

                        lblTopRecruiter.Text = topRecruiter;
                        lblTopPackage.Text = highestPackage.ToString("F2") + " LPA";
                        lblTotalCompanies.Text = reportTable.Rows.Count.ToString();
                    }
                    else
                    {
                        lblTopRecruiter.Text = "N/A";
                        lblTopPackage.Text = "0.00 LPA";
                        lblTotalCompanies.Text = "0";
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading company report: " + ex.Message, true);
            }
        }

        private void LoadStudentReport()
        {
            try
            {
                using (SqlConnection con = new SqlConnection(conStr))
                {
                    con.Open();

                    // Get all students with their placements
                    string query = @"
                        SELECT 
                            s.StudentId,
                            s.FullName,
                            s.Register_No,
                            s.Department,
                            p.CompanyName,
                            p.Package
                        FROM tbl_Students s
                        LEFT JOIN tbl_Placements p ON s.StudentId = p.StudentID
                        WHERE s.FullName IS NOT NULL
                        ORDER BY s.FullName";

                    SqlCommand cmd = new SqlCommand(query, con);
                    SqlDataReader reader = cmd.ExecuteReader();

                    Dictionary<int, StudentInfo> students = new Dictionary<int, StudentInfo>();

                    while (reader.Read())
                    {
                        int studentId = Convert.ToInt32(reader["StudentId"]);

                        if (!students.ContainsKey(studentId))
                        {
                            students[studentId] = new StudentInfo();
                            students[studentId].StudentId = studentId;
                            students[studentId].FullName = reader["FullName"].ToString();
                            students[studentId].RegisterNo = reader["Register_No"].ToString();
                            students[studentId].Department = reader["Department"].ToString();
                            students[studentId].Companies = new List<string>();
                            students[studentId].Packages = new List<decimal>();
                        }

                        string company = reader["CompanyName"] != DBNull.Value ? reader["CompanyName"].ToString() : "";

                        if (reader["Package"] != DBNull.Value)
                        {
                            decimal packageValue = Convert.ToDecimal(reader["Package"]);

                            if (!string.IsNullOrEmpty(company) && packageValue > 0)
                            {
                                if (!students[studentId].Companies.Contains(company))
                                    students[studentId].Companies.Add(company);

                                students[studentId].Packages.Add(packageValue);
                            }
                        }
                    }
                    reader.Close();
                    con.Close();

                    // Create student report - only students with placements
                    DataTable reportTable = new DataTable();
                    reportTable.Columns.Add("FullName", typeof(string));
                    reportTable.Columns.Add("RegisterNo", typeof(string));
                    reportTable.Columns.Add("Department", typeof(string));
                    reportTable.Columns.Add("Companies", typeof(string));
                    reportTable.Columns.Add("TotalOffers", typeof(int));
                    reportTable.Columns.Add("HighestPackage", typeof(decimal));
                    reportTable.Columns.Add("TotalPackages", typeof(decimal));

                    List<StudentReportItem> reportItems = new List<StudentReportItem>();

                    foreach (var student in students.Values)
                    {
                        if (student.Packages.Count > 0)
                        {
                            StudentReportItem item = new StudentReportItem();
                            item.FullName = student.FullName;
                            item.RegisterNo = student.RegisterNo;
                            item.Department = student.Department;
                            item.TotalOffers = student.Packages.Count;

                            decimal highestPackage = 0;
                            decimal totalPackages = 0;

                            foreach (decimal pkg in student.Packages)
                            {
                                totalPackages += pkg;
                                if (pkg > highestPackage)
                                    highestPackage = pkg;
                            }

                            item.HighestPackage = highestPackage;
                            item.TotalPackages = totalPackages;

                            StringBuilder companies = new StringBuilder();
                            for (int i = 0; i < student.Companies.Count; i++)
                            {
                                if (i > 0) companies.Append(", ");
                                companies.Append(student.Companies[i]);
                            }
                            item.Companies = companies.ToString();

                            reportItems.Add(item);
                        }
                    }

                    // Sort by total offers and highest package
                    reportItems.Sort(delegate(StudentReportItem a, StudentReportItem b)
                    {
                        if (a.TotalOffers != b.TotalOffers)
                            return b.TotalOffers.CompareTo(a.TotalOffers);
                        return b.HighestPackage.CompareTo(a.HighestPackage);
                    });

                    // Take top 20
                    int count = 0;
                    foreach (StudentReportItem item in reportItems)
                    {
                        if (count++ >= 20) break;
                        reportTable.Rows.Add(item.FullName, item.RegisterNo, item.Department,
                            item.Companies, item.TotalOffers, item.HighestPackage, item.TotalPackages);
                    }

                    gvStudentReport.DataSource = reportTable;
                    gvStudentReport.DataBind();
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading student report: " + ex.Message, true);
            }
        }

        private void LoadDriveReport()
        {
            try
            {
                using (SqlConnection con = new SqlConnection(conStr))
                {
                    con.Open();

                    // Get all drives
                    string driveQuery = @"
                        SELECT 
                            DriveId,
                            Company_Name,
                            Date,
                            Location,
                            Course,
                            Package
                        FROM tbl_Drive
                        WHERE Company_Name IS NOT NULL
                        ORDER BY Date DESC";

                    SqlCommand driveCmd = new SqlCommand(driveQuery, con);
                    SqlDataReader driveReader = driveCmd.ExecuteReader();

                    List<DriveReportInfo> drives = new List<DriveReportInfo>();

                    while (driveReader.Read())
                    {
                        DriveReportInfo drive = new DriveReportInfo();
                        drive.DriveId = Convert.ToInt32(driveReader["DriveId"]);
                        drive.CompanyName = driveReader["Company_Name"].ToString();
                        drive.Location = driveReader["Location"] != DBNull.Value ? driveReader["Location"].ToString() : "TBD";
                        drive.Course = driveReader["Course"] != DBNull.Value ? driveReader["Course"].ToString() : "All";
                        drive.PackageOffered = driveReader["Package"] != DBNull.Value ? Convert.ToDecimal(driveReader["Package"]) : 0;

                        string dateString = driveReader["Date"] != DBNull.Value ? driveReader["Date"].ToString() : "";
                        DateTime tempDate;
                        if (DateTime.TryParse(dateString, out tempDate))
                        {
                            drive.DriveDate = tempDate;
                        }
                        else
                        {
                            drive.DriveDate = DateTime.MinValue;
                        }

                        drives.Add(drive);
                    }
                    driveReader.Close();

                    // Get applications count for each drive
                    Dictionary<int, int> applicationsCount = new Dictionary<int, int>();
                    string appQuery = "SELECT DriveID, COUNT(*) as Count FROM tbl_DriveApplications GROUP BY DriveID";
                    SqlCommand appCmd = new SqlCommand(appQuery, con);
                    SqlDataReader appReader = appCmd.ExecuteReader();

                    while (appReader.Read())
                    {
                        int driveId = Convert.ToInt32(appReader["DriveID"]);
                        int count = Convert.ToInt32(appReader["Count"]);
                        applicationsCount[driveId] = count;
                    }
                    appReader.Close();

                    // Get selections count for each company
                    string selQuery = "SELECT CompanyName, COUNT(DISTINCT StudentID) as Count FROM tbl_Placements WHERE Package > 0 GROUP BY CompanyName";
                    SqlCommand selCmd = new SqlCommand(selQuery, con);
                    SqlDataReader selReader = selCmd.ExecuteReader();

                    Dictionary<string, int> selectionsCount = new Dictionary<string, int>();

                    while (selReader.Read())
                    {
                        string company = selReader["CompanyName"].ToString();
                        int count = Convert.ToInt32(selReader["Count"]);
                        selectionsCount[company] = count;
                    }
                    selReader.Close();
                    con.Close();

                    // Create drive report
                    DataTable reportTable = new DataTable();
                    reportTable.Columns.Add("CompanyName", typeof(string));
                    reportTable.Columns.Add("DriveDate", typeof(DateTime));
                    reportTable.Columns.Add("Location", typeof(string));
                    reportTable.Columns.Add("Course", typeof(string));
                    reportTable.Columns.Add("Applied", typeof(int));
                    reportTable.Columns.Add("Selected", typeof(int));
                    reportTable.Columns.Add("Package", typeof(decimal));
                    reportTable.Columns.Add("SelectionRate", typeof(decimal));

                    foreach (DriveReportInfo drive in drives)
                    {
                        int applied = applicationsCount.ContainsKey(drive.DriveId) ? applicationsCount[drive.DriveId] : 0;
                        int selected = selectionsCount.ContainsKey(drive.CompanyName) ? selectionsCount[drive.CompanyName] : 0;
                        decimal selectionRate = applied > 0 ? (decimal)selected / applied * 100 : 0;

                        reportTable.Rows.Add(
                            drive.CompanyName,
                            drive.DriveDate,
                            drive.Location,
                            drive.Course,
                            applied,
                            selected,
                            drive.PackageOffered,
                            selectionRate
                        );
                    }

                    gvDriveReport.DataSource = reportTable;
                    gvDriveReport.DataBind();
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading drive report: " + ex.Message, true);
            }
        }

        protected void Tab_Click(object sender, EventArgs e)
        {
            Button btn = (Button)sender;
            currentReport = btn.CommandName;

            SetActiveTab(currentReport);

            // Hide all panels
            pnlDeptReport.Visible = false;
            pnlYearReport.Visible = false;
            pnlCompanyReport.Visible = false;
            pnlStudentReport.Visible = false;
            pnlDriveReport.Visible = false;

            // Show selected panel and load data
            switch (currentReport)
            {
                case "Dept":
                    pnlDeptReport.Visible = true;
                    LoadDepartmentReport();
                    break;
                case "Year":
                    pnlYearReport.Visible = true;
                    LoadYearReport();
                    break;
                case "Company":
                    pnlCompanyReport.Visible = true;
                    LoadCompanyReport();
                    break;
                case "Student":
                    pnlStudentReport.Visible = true;
                    LoadStudentReport();
                    break;
                case "Drive":
                    pnlDriveReport.Visible = true;
                    LoadDriveReport();
                    break;
            }
        }

        private void SetActiveTab(string activeReport)
        {
            // Reset all tabs
            btnDeptReport.CssClass = "tab-btn";
            btnYearReport.CssClass = "tab-btn";
            btnCompanyReport.CssClass = "tab-btn";
            btnStudentReport.CssClass = "tab-btn";
            btnDriveReport.CssClass = "tab-btn";

            // Set active tab
            switch (activeReport)
            {
                case "Dept":
                    btnDeptReport.CssClass = "tab-btn active";
                    break;
                case "Year":
                    btnYearReport.CssClass = "tab-btn active";
                    break;
                case "Company":
                    btnCompanyReport.CssClass = "tab-btn active";
                    break;
                case "Student":
                    btnStudentReport.CssClass = "tab-btn active";
                    break;
                case "Drive":
                    btnDriveReport.CssClass = "tab-btn active";
                    break;
            }
        }

        protected void btnExportDept_Click(object sender, EventArgs e)
        {
            ExportToExcel(gvDeptReport, "Department_Report");
        }

        

        protected void btnExportYear_Click(object sender, EventArgs e)
        {
            ExportToExcel(gvYearReport, "Yearly_Report");
        }

       
        protected void btnExportCompany_Click(object sender, EventArgs e)
        {
            ExportToExcel(gvCompanyReport, "Company_Report");
        }

        

        protected void btnExportStudent_Click(object sender, EventArgs e)
        {
            ExportToExcel(gvStudentReport, "Student_Report");
        }

        
        protected void btnExportDrive_Click(object sender, EventArgs e)
        {
            ExportToExcel(gvDriveReport, "Drive_Report");
        }


        private void ExportToExcel(GridView gridView, string fileName)
        {
            try
            {
                if (gridView.Rows.Count == 0)
                {
                    ShowMessage("No data to export!", true);
                    return;
                }

                Response.Clear();
                Response.AddHeader("content-disposition", "attachment;filename=" + fileName + "_" + DateTime.Now.ToString("yyyyMMdd") + ".xls");
                Response.Charset = "";
                Response.ContentType = "application/vnd.ms-excel";
                System.IO.StringWriter stringWriter = new System.IO.StringWriter();
                System.Web.UI.HtmlTextWriter htmlWriter = new System.Web.UI.HtmlTextWriter(stringWriter);
                gridView.RenderControl(htmlWriter);
                Response.Write(stringWriter.ToString());
                Response.End();
            }
            catch (Exception ex)
            {
                ShowMessage("Error exporting to Excel: " + ex.Message, true);
            }
        }

        public override void VerifyRenderingInServerForm(Control control)
        {
            // Required for gridview export to work
        }

        protected void btnBack_Click(object sender, EventArgs e)
        {
            Response.Redirect("Dashboard.aspx");
        }

        private void ShowMessage(string message, bool isError)
        {
            lblMessage.Text = message;
            pnlMessage.Visible = true;
            pnlMessage.CssClass = isError ? "message-panel message-error" : "message-panel message-success";
        }
    }

    // Helper classes
    public class PlacementInfo
    {
        public decimal Package { get; set; }
        public string CompanyName { get; set; }
    }

    public class DriveInfo
    {
        public string CompanyName { get; set; }
        public string Sector { get; set; }
        public decimal PackageOffered { get; set; }
        public DateTime DriveDate { get; set; }
    }

    public class StudentInfo
    {
        public int StudentId { get; set; }
        public string FullName { get; set; }
        public string RegisterNo { get; set; }
        public string Department { get; set; }
        public List<string> Companies { get; set; }
        public List<decimal> Packages { get; set; }
    }

    public class StudentReportItem
    {
        public string FullName { get; set; }
        public string RegisterNo { get; set; }
        public string Department { get; set; }
        public string Companies { get; set; }
        public int TotalOffers { get; set; }
        public decimal HighestPackage { get; set; }
        public decimal TotalPackages { get; set; }
    }

    public class DriveReportInfo
    {
        public int DriveId { get; set; }
        public string CompanyName { get; set; }
        public DateTime DriveDate { get; set; }
        public string Location { get; set; }
        public string Course { get; set; }
        public decimal PackageOffered { get; set; }
    }
}