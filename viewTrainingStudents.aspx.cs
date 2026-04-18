using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI.WebControls;

namespace Placement_Automation
{
    public partial class ViewTrainingStudents : System.Web.UI.Page
    {
        private string connectionString = ConfigurationManager.ConnectionStrings["PlacementConnectionString"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                if (Request.QueryString["SessionID"] != null)
                {
                    int sessionId = Convert.ToInt32(Request.QueryString["SessionID"]);
                    LoadTrainingInfo(sessionId);
                    LoadStudents(sessionId);
                }
                else
                {
                    Response.Redirect("AddTraining.aspx");
                }
            }
        }

        private void LoadTrainingInfo(int sessionId)
        {
            using (SqlConnection conn = new SqlConnection(connectionString))
            {
                string query = @"SELECT Training_Title, Resource_Person, [From], [To], Venue, No_Of_Beneficiaries 
                               FROM tbl_TrainingSessions WHERE SessionID = @SessionID";

                using (SqlCommand cmd = new SqlCommand(query, conn))
                {
                    cmd.Parameters.AddWithValue("@SessionID", sessionId);
                    conn.Open();
                    SqlDataReader reader = cmd.ExecuteReader();

                    if (reader.Read())
                    {
                        lblTrainingTitle.Text = reader["Training_Title"].ToString();
                        lblResourcePerson.Text = reader["Resource_Person"].ToString();
                        DateTime fromDate = Convert.ToDateTime(reader["From"]);
                        DateTime toDate = Convert.ToDateTime(reader["To"]);
                        lblDate.Text = fromDate.ToString("dd-MMM-yyyy") + " to " + toDate.ToString("dd-MMM-yyyy");
                        lblVenue.Text = reader["Venue"].ToString();
                        lblTotal.Text = reader["No_Of_Beneficiaries"].ToString();
                    }
                    reader.Close();
                }
            }
        }

        private void LoadStudents(int sessionId)
        {
            DataTable dt = new DataTable();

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
                        da.Fill(dt);
                    }
                }
            }

            gvStudents.DataSource = dt;
            gvStudents.DataBind();
        }

        protected void gvStudents_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvStudents.PageIndex = e.NewPageIndex;
            if (Request.QueryString["SessionID"] != null)
            {
                int sessionId = Convert.ToInt32(Request.QueryString["SessionID"]);
                LoadStudents(sessionId);
            }
        }

        protected void btnBack_Click(object sender, EventArgs e)
        {
            Response.Redirect("AddTraining.aspx");
        }
    }
}