<%@ Page Title="Add Company" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="AddCompany.aspx.cs" Inherits="Placement_Automation.AddCompany" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <title>Add Company - Placement Portal</title>
    <style type="text/css">
        /* Main container */.container
        {
            max-width: 1100px; <ahref="AddCompany.aspx">AddCompany.aspx</a>margin:0auto;background:white;border-radius:20px;box-shadow:020px60pxrgba(0, 0, 0, 0.3);overflow:hidden;}/* Header with blue gradient */
        .header
        {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
            padding: 30px 40px;
            text-align: center;
        }
        .header h2
        {
            font-size: 2.2em;
            margin-bottom: 10px;
            font-weight: 600;
        }
        .header p
        {
            font-size: 1.1em;
            opacity: 0.9;
        }
        /* Form body */.form-body
        {
            padding: 40px;
            background: #ffffff;
        }
        /* Message styles */.msg
        {
            padding: 15px 20px;
            border-radius: 12px;
            margin-bottom: 30px;
            display: flex;
            align-items: center;
            animation: slideDown 0.5s ease;
            position: relative;
            font-weight: 500;
        }
        .msg.success
        {
            background: #d4edda;
            border-left: 6px solid #28a745;
            color: #155724;
        }
        .msg.error
        {
            background: #f8d7da;
            border-left: 6px solid #dc3545;
            color: #721c24;
        }
        .msg.warning
        {
            background: #fff3cd;
            border-left: 6px solid #ffc107;
            color: #856404;
        }
        @keyframes@keyframesslideDown{from{opacity:0;transform:translateY(-20px);}
        to
        {
            opacity: 1;
            transform: translateY(0);
        }
        }/* Form grid - 3 columns */
        .form-grid
        {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 25px;
        }
        /* Two column grid for sections */.form-grid-2
        {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 25px;
        }
        @media screen and (max-width: 992px)
        {
            .form-grid
            {
                grid-template-columns: repeat(2, 1fr);
            }
        }
        @media screen and (max-width: 768px)
        {
            .form-grid
            {
                grid-template-columns: 1fr;
            }
            .form-grid-2
            {
                grid-template-columns: 1fr;
            }
            .form-body
            {
                padding: 25px;
            }
            .header
            {
                padding: 25px 20px;
            }
            .header h2
            {
                font-size: 1.8em;
            }
        }
        /* Section headers */.section-header
        {
            grid-column: 1 / -1;
            margin: 20px 0 10px 0;
            padding-bottom: 10px;
            border-bottom: 2px solid #e0e7ff;
            color: #1e3c72;
            font-size: 1.4em;
            font-weight: 600;
            display: flex;
            align-items: center;
        }
        .section-header i
        {
            background: #1976d2;
            color: white;
            width: 35px;
            height: 35px;
            border-radius: 8px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            margin-right: 15px;
            font-style: normal;
        }
        .section-header:first-of-type
        {
            margin-top: 0;
        }
        /* Form field styles */.form-group
        {
            display: flex;
            flex-direction: column;
        }
        .form-group label
        {
            font-weight: 600;
            color: #1e3c72;
            margin-bottom: 8px;
            font-size: 0.95em;
            display: flex;
            align-items: center;
        }
        .form-group label i
        {
            color: #1976d2;
            margin-right: 8px;
            font-style: normal;
            font-weight: 500;
        }
        .form-control
        {
            padding: 12px 16px;
            border: 2px solid #e0e7ff;
            border-radius: 12px;
            font-size: 1em;
            transition: all 0.3s ease;
            background: white;
            width: 100%;
            outline: none;
        }
        .form-control:focus
        {
            border-color: #1976d2;
            box-shadow: 0 0 0 4px rgba(25, 118, 210, 0.1);
        }
        .form-control:hover
        {
            border-color: #003366;
        }
        select.form-control
        {
            appearance: none;
            background-image: url( "data:image/svg+xml;charset=UTF-8,%3csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='%231976d2' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'%3e%3cpolyline points='6 9 12 15 18 9'%3e%3c/polyline%3e%3c/svg%3e" );
            background-repeat: no-repeat;
            background-position: right 16px center;
            background-size: 16px;
        }
        /* Full width fields */.full-width
        {
            grid-column: 1 / -1;
        }
        /* Button styles */.btn
        {
            padding: 12px 30px;
            border: none;
            border-radius: 50px;
            font-size: 1em;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            box-shadow: 0 4px 15px rgba(25, 118, 210, 0.3);
            min-width: 150px;
        }
        .btn-primary
        {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
        }
        .btn-primary:hover
        {
            background: linear-gradient(135deg, #002244 0%, #1565c0 100%);
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(25, 118, 210, 0.4);
        }
        .btn-secondary
        {
            background: white;
            color: #1976d2;
            border: 2px solid #1976d2;
            padding: 12px 30px;
            border-radius: 50px;
            font-size: 1em;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            min-width: 150px;
        }
        .btn-secondary:hover
        {
            background: #e3f2fd;
            transform: translateY(-2px);
        }
        .button-section
        {
            margin-top: 35px;
            display: flex;
            gap: 20px;
            align-items: center;
            flex-wrap: wrap;
            justify-content: flex-end;
        }
        /* Helper text */.hint
        {
            font-size: 0.8em;
            color: #6c757d;
            margin-top: 6px;
            margin-left: 4px;
        }
        /* Required field indicator */.required::after
        {
            content: " *";
            color: #dc3545;
            font-weight: bold;
        }
        /* Simple Dialog */.dialog-overlay
        {
            display: none;
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(0, 0, 0, 0.5);
            z-index: 9999;
            justify-content: center;
            align-items: center;
        }
        .dialog-box
        {
            background: white;
            border-radius: 15px;
            width: 90%;
            max-width: 400px;
            padding: 25px;
            text-align: center;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.2);
            animation: dialogPop 0.2s ease;
        }
        @keyframes@keyframesdialogPop{from{transform:scale(0.9);opacity:0;}
        to
        {
            transform: scale(1);
            opacity: 1;
        }
        }
        .dialog-icon
        {
            font-size: 3.5em;
            margin-bottom: 15px;
        }
        .dialog-title
        {
            font-size: 1.5em;
            font-weight: 700;
            color: #1e3c72;
            margin-bottom: 10px;
        }
        .dialog-message
        {
            color: #666;
            margin-bottom: 25px;
            line-height: 1.5;
            font-size: 1em;
        }
        .dialog-buttons
        {
            display: flex;
            gap: 10px;
            justify-content: center;
        }
        .dialog-btn
        {
            padding: 10px 30px;
            border: none;
            border-radius: 8px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.2s ease;
            font-size: 1em;
            min-width: 120px;
        }
        .dialog-btn-primary
        {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
        }
        .dialog-btn-primary:hover
        {
            background: linear-gradient(135deg, #002244 0%, #1565c0 100%);
        }
        .dialog-btn-success
        {
            background: #28a745;
            color: white;
        }
        .dialog-btn-success:hover
        {
            background: #218838;
        }
        .dialog-btn-error
        {
            background: #dc3545;
            color: white;
        }
        .dialog-btn-error:hover
        {
            background: #c82333;
        }
        /* Company list section */.company-list-section
        {
            background: #f5f9ff;
            padding: 25px;
            border-radius: 15px;
            margin-top: 30px;
            border: 2px solid #e0e7ff;
        }
        .company-list-section h3
        {
            color: #1e3c72;
            margin-bottom: 20px;
            font-size: 1.3em;
            display: flex;
            align-items: center;
        }
        .company-list-section h3 i
        {
            background: #1976d2;
            color: white;
            width: 30px;
            height: 30px;
            border-radius: 8px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            margin-right: 10px;
            font-style: normal;
        }
        .company-table
        {
            width: 100%;
            border-collapse: collapse;
        }
        .company-table th
        {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
            padding: 12px;
            font-weight: 600;
            text-align: left;
        }
        .company-table td
        {
            padding: 12px;
            border-bottom: 1px solid #e0e7ff;
        }
        .company-table tr:hover
        {
            background: #f5f9ff;
        }
        .company-grid
        {
            max-height: 300px;
            overflow-y: auto;
            border: 2px solid #e0e7ff;
            border-radius: 12px;
            background: white;
        }
        /* Validation summary */.validation-summary
        {
            background: #f8d7da;
            border-left: 6px solid #dc3545;
            color: #721c24;
            padding: 15px 20px;
            border-radius: 12px;
            margin-bottom: 20px;
        }
        .validation-summary ul
        {
            margin-left: 20px;
        }
    </style>

    <script type="text/javascript">
        // Show success dialog
        function showSuccessDialog(message) {
            document.getElementById('dialogIcon').innerHTML = '&#9989;';
            document.getElementById('dialogTitle').innerHTML = 'Success!';
            document.getElementById('dialogMessage').innerHTML = message;
            document.getElementById('dialogOkBtn').className = 'dialog-btn dialog-btn-success';
            document.getElementById('simpleDialog').style.display = 'flex';
        }

        // Show error dialog
        function showErrorDialog(message) {
            document.getElementById('dialogIcon').innerHTML = '&#10060;';
            document.getElementById('dialogTitle').innerHTML = 'Error!';
            document.getElementById('dialogMessage').innerHTML = message;
            document.getElementById('dialogOkBtn').className = 'dialog-btn dialog-btn-error';
            document.getElementById('simpleDialog').style.display = 'flex';
        }

        // Show warning dialog
        function showWarningDialog(message) {
            document.getElementById('dialogIcon').innerHTML = '&#9888;';
            document.getElementById('dialogTitle').innerHTML = 'Warning!';
            document.getElementById('dialogMessage').innerHTML = message;
            document.getElementById('dialogOkBtn').className = 'dialog-btn dialog-btn-primary';
            document.getElementById('simpleDialog').style.display = 'flex';
        }

        // Hide dialog
        function hideDialog() {
            document.getElementById('simpleDialog').style.display = 'none';
        }

        // Reset confirmation
        function confirmReset() {
            return confirm('Are you sure you want to reset the form? All entered data will be lost.');
        }

        // Validate mobile number
        function validateMobile(input) {
            input.value = input.value.replace(/[^0-9]/g, '');
            if (input.value.length > 10) {
                input.value = input.value.slice(0, 10);
            }
        }
    </script>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <!-- Simple Dialog Box -->
    <div id="simpleDialog" class="dialog-overlay">
        <div class="dialog-box">
            <div class="dialog-icon" id="dialogIcon">&#9989;</div>
            <div class="dialog-title" id="dialogTitle">Success</div>
            <div class="dialog-message" id="dialogMessage">Company added successfully!</div>
            <div class="dialog-buttons">
                <button type="button" class="dialog-btn dialog-btn-primary" id="dialogOkBtn" onclick="hideDialog()">OK</button>
            </div>
        </div>
    </div>

    <div class="container">
        <div class="header">
            <h2>🏢 Add Company & Contact Person</h2>
            <p>Register new companies and their SPOCs for placement drives</p>
        </div>

        <div class="form-body">

            <!-- Company Information Section -->
            <div class="section-header">
                <i>🏢</i> Company Information
            </div>
            <div class="form-grid">
                <!-- Company Name (Required) -->
                <div class="form-group">
                    <label><i>🏢</i> <span class="required">Company Name</span></label>
                    <asp:TextBox ID="txtCompanyName" runat="server" CssClass="form-control" 
                        placeholder="Enter company name" MaxLength="50"></asp:TextBox>
                    <asp:RequiredFieldValidator ID="rfvCompanyName" runat="server" 
                        ControlToValidate="txtCompanyName" ValidationGroup="AddCompany" ErrorMessage="Company Name is required"
                        Display="None" SetFocusOnError="true"></asp:RequiredFieldValidator>
                </div>

                <!-- Sector -->
                <div class="form-group">
                    <label><i>📊</i> <span class="required">Sector/Industry</span></label>
                    <asp:DropDownList ID="ddlSector" runat="server" CssClass="form-control">
                        <asp:ListItem Text="-- Select Sector --" Value=""></asp:ListItem>
                        <asp:ListItem Text="Information Technology" Value="Information Technology"></asp:ListItem>
                        <asp:ListItem Text="Banking & Financial Services" Value="Banking & Financial Services"></asp:ListItem>
                        <asp:ListItem Text="Consulting" Value="Consulting"></asp:ListItem>
                        <asp:ListItem Text="Manufacturing" Value="Manufacturing"></asp:ListItem>
                        <asp:ListItem Text="Healthcare" Value="Healthcare"></asp:ListItem>
                        <asp:ListItem Text="Education" Value="Education"></asp:ListItem>
                        <asp:ListItem Text="Retail" Value="Retail"></asp:ListItem>
                        <asp:ListItem Text="Telecommunications" Value="Telecommunications"></asp:ListItem>
                        <asp:ListItem Text="Automotive" Value="Automotive"></asp:ListItem>
                        <asp:ListItem Text="Pharmaceutical" Value="Pharmaceutical"></asp:ListItem>
                        <asp:ListItem Text="Other" Value="Other"></asp:ListItem>
                    </asp:DropDownList>
                    <asp:RequiredFieldValidator ID="rfvSector" runat="server" 
                        ControlToValidate="ddlSector" ValidationGroup="AddCompany" ErrorMessage="Sector/Industry is required"
                        Display="None" SetFocusOnError="true" InitialValue=""></asp:RequiredFieldValidator>
                </div>

                <!-- Location -->
                <div class="form-group">
                    <label><i>📍</i> <span class="required">Location</span></label>
                    <asp:TextBox ID="txtLocation" runat="server" CssClass="form-control" 
                        placeholder="Enter company location" MaxLength="50"></asp:TextBox>
                    <asp:RequiredFieldValidator ID="rfvLocation" runat="server" 
                        ControlToValidate="txtLocation" ValidationGroup="AddCompany" ErrorMessage="Location is required"
                        Display="None" SetFocusOnError="true"></asp:RequiredFieldValidator>
                </div>
            </div>

            <!-- Contact Person Information Section -->
            <div class="section-header">
                <i>👤</i> Contact Person Details
            </div>
            <div class="form-grid">
                <!-- Title -->
                <div class="form-group">
                    <label><i>📋</i> <span class="required">Title</span></label>
                    <asp:DropDownList ID="ddlTitle" runat="server" CssClass="form-control">
                        <asp:ListItem Text="-- Select Title --" Value=""></asp:ListItem>
                        <asp:ListItem Text="Mr." Value="Mr."></asp:ListItem>
                        <asp:ListItem Text="Ms." Value="Ms."></asp:ListItem>
                        <asp:ListItem Text="Mrs." Value="Mrs."></asp:ListItem>
                        <asp:ListItem Text="Dr." Value="Dr."></asp:ListItem>
                        <asp:ListItem Text="Prof." Value="Prof."></asp:ListItem>
                    </asp:DropDownList>
                    <asp:RequiredFieldValidator ID="rfvTitle" runat="server" 
                        ControlToValidate="ddlTitle" ValidationGroup="AddCompany" ErrorMessage="Title is required"
                        Display="None" SetFocusOnError="true" InitialValue=""></asp:RequiredFieldValidator>
                </div>

                <!-- First Name -->
                <div class="form-group">
                    <label><i>👤</i> <span class="required">First Name</span></label>
                    <asp:TextBox ID="txtFirstName" runat="server" CssClass="form-control" 
                        placeholder="Enter first name" MaxLength="50"></asp:TextBox>
                    <asp:RequiredFieldValidator ID="rfvFirstName" runat="server" 
                        ControlToValidate="txtFirstName" ValidationGroup="AddCompany" ErrorMessage="First Name is required"
                        Display="None" SetFocusOnError="true"></asp:RequiredFieldValidator>
                </div>

                <!-- Last Name -->
                <div class="form-group">
                    <label><i>👤</i> <span class="required">Last Name</span></label>
                    <asp:TextBox ID="txtLastName" runat="server" CssClass="form-control" 
                        placeholder="Enter last name" MaxLength="50"></asp:TextBox>
                    <asp:RequiredFieldValidator ID="rfvLastName" runat="server" 
                        ControlToValidate="txtLastName" ErrorMessage="Last Name is required"
                        Display="None" ValidationGroup="AddCompany" SetFocusOnError="true"></asp:RequiredFieldValidator>
                </div>

                <!-- Designation -->
                <div class="form-group">
                    <label><i>💼</i> <span class="required">Designation</span></label>
                    <asp:TextBox ID="txtDesignation" runat="server" CssClass="form-control" 
                        placeholder="Enter designation" MaxLength="50"></asp:TextBox>
                    <asp:RequiredFieldValidator ID="rfvDesignation" runat="server" 
                        ControlToValidate="txtDesignation" ErrorMessage="Designation is required"
                        Display="None" ValidationGroup="AddCompany" SetFocusOnError="true"></asp:RequiredFieldValidator>
                </div>

                <!-- Organisation -->
                <div class="form-group">
                    <label><i>🏢</i> <span class="required">Organisation/Department</span></label>
                    <asp:TextBox ID="txtOrganisation" runat="server" CssClass="form-control" 
                        placeholder="Enter organisation/department" MaxLength="50"></asp:TextBox>
                    <asp:RequiredFieldValidator ID="rfvOrganisation" runat="server" 
                        ControlToValidate="txtOrganisation" ValidationGroup="AddCompany" ErrorMessage="Organisation is required"
                        Display="None" SetFocusOnError="true"></asp:RequiredFieldValidator>
                </div>

                <!-- Department -->
                <div class="form-group">
                    <label><i>📑</i> Department</label>
                    <asp:TextBox ID="txtDepartment" runat="server" CssClass="form-control" 
                        placeholder="Enter department" MaxLength="50"></asp:TextBox>
                </div>
            </div>

            <!-- Contact Information Section -->
            <div class="section-header">
                <i>📞</i> Contact Information
            </div>
            <div class="form-grid-2">
                <!-- Industry -->
                <div class="form-group">
                    <label><i>🏭</i> <span class="required">Industry</span></label>
                    <asp:TextBox ID="txtIndustry" runat="server" CssClass="form-control" 
                        placeholder="Enter industry" MaxLength="50"></asp:TextBox>
                    <asp:RequiredFieldValidator ID="rfvIndustry" runat="server" ValidationGroup="AddCompany"
                        ControlToValidate="txtIndustry" ErrorMessage="Industry is required"
                        Display="None" SetFocusOnError="true"></asp:RequiredFieldValidator>
                </div>

                <!-- Official Email -->
                <div class="form-group">
                    <label><i>📧</i> <span class="required">Official Email</span></label>
                    <asp:TextBox ID="txtOfficialMail" runat="server" CssClass="form-control" 
                        placeholder="Enter official email" MaxLength="50"></asp:TextBox>
                    <asp:RequiredFieldValidator ID="rfvOfficialMail" runat="server" ValidationGroup="AddCompany"
                        ControlToValidate="txtOfficialMail" ErrorMessage="Official Email is required"
                        Display="None" SetFocusOnError="true"></asp:RequiredFieldValidator>
                    <asp:RegularExpressionValidator ID="revOfficialMail" runat="server" 
                        ControlToValidate="txtOfficialMail" ValidationGroup="AddCompany"
                        ErrorMessage="Please enter a valid email address" 
                        ValidationExpression="\w+([-+.']\w+)*@\w+([-.]\w+)*\.\w+([-.]\w+)*" 
                        Display="None"></asp:RegularExpressionValidator>
                </div>

                <!-- Personal Email -->
                <div class="form-group">
                    <label><i>📧</i> Personal Email</label>
                    <asp:TextBox ID="txtPersonalMail" runat="server" CssClass="form-control" 
                        placeholder="Enter personal email" MaxLength="50"></asp:TextBox>
                    <asp:RegularExpressionValidator ID="revPersonalMail" runat="server" ValidationGroup="AddCompany"
                        ControlToValidate="txtPersonalMail" 
                        ErrorMessage="Please enter a valid email address" 
                        ValidationExpression="\w+([-+.']\w+)*@\w+([-.]\w+)*\.\w+([-.]\w+)*" 
                        Display="None"></asp:RegularExpressionValidator>
                </div>

                <!-- Mobile Number -->
                <div class="form-group">
                    <label><i>📱</i> <span class="required">Mobile Number</span></label>
                    <asp:TextBox ID="txtMobileNo" runat="server" CssClass="form-control" 
                        placeholder="Enter 10-digit mobile number" MaxLength="10" 
                        onkeyup="validateMobile(this)"></asp:TextBox>
                    <asp:RequiredFieldValidator ID="rfvMobileNo" runat="server" 
                        ControlToValidate="txtMobileNo" ErrorMessage="Mobile Number is required" ValidationGroup="AddCompany"
                        Display="None" SetFocusOnError="true"></asp:RequiredFieldValidator>
                    <asp:RegularExpressionValidator ID="revMobileNo" runat="server" 
                        ControlToValidate="txtMobileNo" ErrorMessage="Mobile Number must be 10 digits"
                        ValidationExpression="^\d{10}$" Display="None"></asp:RegularExpressionValidator>
                </div>

                <!-- Office Address -->
                <div class="form-group full-width">
                    <label><i>🏢</i> <span class="required">Office Address</span></label>
                    <asp:TextBox ID="txtOfficeAddress" runat="server" CssClass="form-control" 
                        placeholder="Enter office address" MaxLength="100" TextMode="MultiLine" 
                        Rows="2"></asp:TextBox>
                    <asp:RequiredFieldValidator ID="rfvOfficeAddress" runat="server" ValidationGroup="AddCompany"
                        ControlToValidate="txtOfficeAddress" ErrorMessage="Office Address is required"
                        Display="None" SetFocusOnError="true"></asp:RequiredFieldValidator>
                </div>

                <!-- Action -->
                <div class="form-group">
                    <label><i>⚡</i> Action</label>
                    <asp:TextBox ID="txtAction" runat="server" CssClass="form-control" 
                        placeholder="Enter action" MaxLength="50"></asp:TextBox>
                </div>

                <!-- Remark -->
                <div class="form-group">
                    <label><i>📝</i> Remark</label>
                    <asp:TextBox ID="txtRemark" runat="server" CssClass="form-control" 
                        placeholder="Enter remark" MaxLength="50"></asp:TextBox>
                </div>
            </div>

            <!-- Button Section -->
            <div class="button-section">
                <asp:Button ID="btnSaveCompany" runat="server" Text="Add Company & SPOC" 
                    CssClass="btn btn-primary" OnClick="btnSaveCompany_Click" ValidationGroup="AddCompany" />
                <asp:Button ID="btnReset" runat="server" Text="Reset Form" CssClass="btn-secondary" 
                    OnClick="btnReset_Click" OnClientClick="return confirmReset();" CausesValidation="false" />
            </div>

            <!-- Additional Info Note -->
            <div style="background: #e3f2fd; border-radius: 30px; padding: 10px 20px; font-size: 0.9em; color: #003366; display: inline-flex; align-items: center; margin-top: 20px;">
                <span style="margin-right: 8px; font-size: 1.1em;">ℹ️</span> 
                Fields marked with <span style="color: #dc3545; font-weight: bold;">*</span> are required
            </div>

            <!-- Company List Section -->
            <div class="company-list-section">
                <h3><i>📋</i> Recently Added Companies</h3>
                <div class="company-grid">
                    <asp:GridView ID="gvCompanies" runat="server" AutoGenerateColumns="false" 
                        CssClass="company-table" GridLines="None" ShowHeaderWhenEmpty="true" 
                        EmptyDataText="No companies added yet" AllowPaging="true" 
                        PageSize="5" OnPageIndexChanging="gvCompanies_PageIndexChanging">
                        <Columns>
                            <asp:BoundField DataField="CompanyId" HeaderText="ID" />
                            <asp:TemplateField HeaderText="Name">
                                <ItemTemplate>
                                    <%# Eval("First_Name") + " " + Eval("Last_Name") %>
                                </ItemTemplate>
                            </asp:TemplateField>
                            <asp:BoundField DataField="Organisation" HeaderText="Organisation" />
                            <asp:BoundField DataField="Designation" HeaderText="Designation" />
                            <asp:BoundField DataField="Industry" HeaderText="Industry" />
                            <asp:BoundField DataField="Official_Mail" HeaderText="Email" />
                            <asp:BoundField DataField="Mobile_No" HeaderText="Mobile" />
                        </Columns>
                        <PagerStyle CssClass="grid-pager" HorizontalAlign="Center" />
                    </asp:GridView>
                </div>
            </div>

            <!-- Hidden field to store CompanyId -->
            <asp:HiddenField ID="hfCompanyId" runat="server" Value="0" />
        </div>
    </div>
</asp:Content>