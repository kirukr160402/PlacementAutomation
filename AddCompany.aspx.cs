using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI.WebControls;

namespace Placement_Automation
{
    public partial class AddCompany : System.Web.UI.Page
    {
        string strConn = ConfigurationManager.ConnectionStrings["PlacementConnectionString"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadCompanies();
            }
        }

        private void LoadCompanies()
        {
            string query = @"SELECT TOP 10 CompanyId, Title, First_Name, Last_Name, Designation, 
                            Organisation, Department, Industry, Official_Mail, Personal_Mail, 
                            Mobile_No, Office_Address, Action, Remark
                            FROM tbl_Company 
                            ORDER BY CompanyId DESC";

            using (SqlConnection conn = new SqlConnection(strConn))
            {
                using (SqlCommand cmd = new SqlCommand(query, conn))
                {
                    using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                    {
                        DataTable dt = new DataTable();
                        da.Fill(dt);
                        gvCompanies.DataSource = dt;
                        gvCompanies.DataBind();
                    }
                }
            }
        }

        protected void btnSaveCompany_Click(object sender, EventArgs e)
        {
            Page.Validate();

            if (Page.IsValid)
            {
                int companyId = SaveContactPerson();
                if (companyId > 0)
                {
                    ShowDialog("Success", "Contact Person details added successfully!", "success");
                    ClearForm();
                    LoadCompanies();
                }
                else
                {
                    ShowDialog("Error", "Failed to save details. Please try again.", "error");
                }
            }
        }

        private int SaveContactPerson()
        {
            using (SqlConnection conn = new SqlConnection(strConn))
            {
                string query = @"INSERT INTO tbl_Company 
                               (Title, First_Name, Last_Name, Designation, Organisation, 
                                Department, Industry, Official_Mail, Personal_Mail, Mobile_No, 
                                Office_Address, Action, Remark, CreatedDate)
                               VALUES 
                               (@Title, @FirstName, @LastName, @Designation, @Organisation,
                                @Department, @Industry, @OfficialMail, @PersonalMail, @MobileNo,
                                @OfficeAddress, @Action, @Remark, GETDATE());
                               SELECT SCOPE_IDENTITY();";

                using (SqlCommand cmd = new SqlCommand(query, conn))
                {
                    cmd.Parameters.AddWithValue("@Title", ddlTitle.SelectedValue);
                    cmd.Parameters.AddWithValue("@FirstName", txtFirstName.Text.Trim());
                    cmd.Parameters.AddWithValue("@LastName", txtLastName.Text.Trim());
                    cmd.Parameters.AddWithValue("@Designation", txtDesignation.Text.Trim());
                    cmd.Parameters.AddWithValue("@Organisation", txtOrganisation.Text.Trim());
                    cmd.Parameters.AddWithValue("@Department", string.IsNullOrEmpty(txtDepartment.Text) ? (object)DBNull.Value : txtDepartment.Text.Trim());
                    cmd.Parameters.AddWithValue("@Industry", string.IsNullOrEmpty(txtIndustry.Text) ? (object)DBNull.Value : txtIndustry.Text.Trim());
                    cmd.Parameters.AddWithValue("@OfficialMail", txtOfficialMail.Text.Trim());
                    cmd.Parameters.AddWithValue("@PersonalMail", string.IsNullOrEmpty(txtPersonalMail.Text) ? (object)DBNull.Value : txtPersonalMail.Text.Trim());
                    cmd.Parameters.AddWithValue("@MobileNo", txtMobileNo.Text.Trim());
                    cmd.Parameters.AddWithValue("@OfficeAddress", string.IsNullOrEmpty(txtOfficeAddress.Text) ? (object)DBNull.Value : txtOfficeAddress.Text.Trim());
                    cmd.Parameters.AddWithValue("@Action", string.IsNullOrEmpty(txtAction.Text) ? (object)DBNull.Value : txtAction.Text.Trim());
                    cmd.Parameters.AddWithValue("@Remark", string.IsNullOrEmpty(txtRemark.Text) ? (object)DBNull.Value : txtRemark.Text.Trim());

                    conn.Open();
                    int companyId = Convert.ToInt32(cmd.ExecuteScalar());
                    return companyId;
                }
            }
        }

        protected void btnReset_Click(object sender, EventArgs e)
        {
            ClearForm();
        }

        private void ClearForm()
        {
            // Remove company-specific fields that don't exist in table
            // txtCompanyName.Text = "";  // REMOVED - no Company_Name column
            // ddlSector.SelectedIndex = 0;  // REMOVED - no Sector column
            // txtLocation.Text = "";  // REMOVED - no Location column

            ddlTitle.SelectedIndex = 0;
            txtFirstName.Text = "";
            txtLastName.Text = "";
            txtDesignation.Text = "";
            txtOrganisation.Text = "";
            txtDepartment.Text = "";
            txtIndustry.Text = "";
            txtOfficialMail.Text = "";
            txtPersonalMail.Text = "";
            txtMobileNo.Text = "";
            txtOfficeAddress.Text = "";
            txtAction.Text = "";
            txtRemark.Text = "";
            hfCompanyId.Value = "0";
        }

        private void ShowDialog(string title, string message, string type)
        {
            string icon = type == "success" ? "✅" : "❌";
            string buttonClass = type == "success" ? "dialog-btn-success" : "dialog-btn-error";

            message = message.Replace("'", "\\\\'").Replace("\\r", " ").Replace("\\n", " ");

            string script = "<script type='text/javascript'>" +
                "document.getElementById('dialogIcon').innerHTML = '" + icon + "';" +
                "document.getElementById('dialogTitle').innerHTML = '" + title + "';" +
                "document.getElementById('dialogMessage').innerHTML = '" + message + "';" +
                "document.getElementById('dialogOkBtn').className = 'dialog-btn " + buttonClass + "';" +
                "document.getElementById('simpleDialog').style.display = 'flex';" +
                "</script>";

            ClientScript.RegisterStartupScript(this.GetType(), "Dialog", script);
        }

        protected void gvCompanies_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvCompanies.PageIndex = e.NewPageIndex;
            LoadCompanies();
        }
    }
}