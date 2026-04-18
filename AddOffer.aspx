<%@ Page Title="Add Placement Offer" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="AddOffer.aspx.cs" Inherits="Placement_Automation.AddOffer" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <title>Add Placement Offer - Placement Portal</title>
    <style type="text/css">
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        .container {
            max-width: 1200px;
            margin: 0 auto;
            background: white;
            border-radius: 20px;
            box-shadow: 0 20px 60px rgba(0, 0, 0, 0.3);
            overflow: hidden;
        }

        .header {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
            padding: 30px;
            text-align: center;
        }

        .header h2 {
            font-size: 2em;
            margin-bottom: 10px;
        }

        .header p {
            font-size: 1em;
            opacity: 0.9;
        }

        .form-container {
            padding: 30px;
        }

        .form-group {
            margin-bottom: 20px;
        }

        label {
            display: block;
            font-weight: 600;
            color: #003366;
            margin-bottom: 8px;
        }

        .required::after {
            content: " *";
            color: #dc3545;
            font-weight: bold;
        }

        .form-control {
            width: 100%;
            padding: 12px;
            border: 2px solid #e0e7ff;
            border-radius: 8px;
            font-size: 1em;
            transition: all 0.3s ease;
            box-sizing: border-box;
        }

        .form-control:focus {
            border-color: #1976d2;
            outline: none;
            box-shadow: 0 0 0 3px rgba(25, 118, 210, 0.1);
        }

        select.form-control {
            background-image: url("data:image/svg+xml;charset=UTF-8,%3csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='%231976d2' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'%3e%3cpolyline points='6 9 12 15 18 9'%3e%3c/polyline%3e%3c/svg%3e");
            background-repeat: no-repeat;
            background-position: right 12px center;
            background-size: 14px;
            appearance: none;
        }

        .date-picker {
            display: flex;
            gap: 10px;
        }

        .calendar-button {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
            border: none;
            border-radius: 8px;
            padding: 0 20px;
            cursor: pointer;
            font-size: 1.1em;
            transition: all 0.3s ease;
            white-space: nowrap;
        }

        .calendar-button:hover {
            background: linear-gradient(135deg, #002244 0%, #1565c0 100%);
            transform: translateY(-2px);
        }

        .file-upload-area {
            border: 2px dashed #1976d2;
            padding: 20px;
            text-align: center;
            border-radius: 8px;
            background: #f8fafc;
            transition: all 0.3s ease;
            cursor: pointer;
        }

        .file-upload-area:hover {
            background: #e3f2fd;
            border-color: #003366;
        }

        .btn {
            padding: 12px 30px;
            border: none;
            border-radius: 30px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            min-width: 140px;
        }

        .btn-primary {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
        }

        .btn-primary:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 15px rgba(25, 118, 210, 0.3);
        }

        .btn-success {
            background: linear-gradient(135deg, #28a745 0%, #20c997 100%);
            color: white;
        }

        .btn-success:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 15px rgba(40, 167, 69, 0.3);
        }

        .btn-warning {
            background: linear-gradient(135deg, #ffc107 0%, #ff9800 100%);
            color: white;
        }

        .btn-warning:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 15px rgba(255, 193, 7, 0.3);
        }

        .btn-danger {
            background: linear-gradient(135deg, #dc3545 0%, #c82333 100%);
            color: white;
        }

        .btn-danger:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 15px rgba(220, 53, 69, 0.3);
        }

        .btn-secondary {
            background: white;
            color: #1976d2;
            border: 2px solid #1976d2;
        }

        .btn-secondary:hover {
            background: #e3f2fd;
            transform: translateY(-2px);
        }

        .student-info {
            background: linear-gradient(135deg, #f5f9ff 0%, #e3f2fd 100%);
            padding: 20px;
            border-radius: 12px;
            margin-bottom: 25px;
            border: 1px solid #e0e7ff;
        }

        .student-info h3 {
            color: #003366;
            margin-bottom: 15px;
            font-size: 1.2em;
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .info-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 15px;
        }

        .info-card {
            background: white;
            padding: 12px 15px;
            border-radius: 10px;
            border: 1px solid #e0e7ff;
        }

        .info-label {
            font-weight: 600;
            color: #1e3c72;
            font-size: 0.85em;
            margin-bottom: 5px;
        }

        .info-value {
            color: #333;
            font-size: 1.1em;
            font-weight: 500;
        }

        .selection-badge {
            display: inline-block;
            background: #28a745;
            color: white;
            padding: 4px 12px;
            border-radius: 20px;
            font-size: 0.85em;
            margin-left: 10px;
        }

        .message-panel {
            padding: 15px 20px;
            border-radius: 10px;
            margin-bottom: 20px;
            text-align: center;
            animation: slideDown 0.3s ease;
        }

        @keyframes slideDown {
            from {
                opacity: 0;
                transform: translateY(-10px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        .message-success {
            background: #d4edda;
            color: #155724;
            border-left: 4px solid #28a745;
        }

        .message-error {
            background: #f8d7da;
            color: #721c24;
            border-left: 4px solid #dc3545;
        }

        .message-info {
            background: #d1ecf1;
            color: #0c5460;
            border-left: 4px solid #17a2b8;
        }

        .button-group {
            text-align: center;
            margin-top: 30px;
            display: flex;
            gap: 15px;
            justify-content: center;
            flex-wrap: wrap;
        }

        .hint {
            font-size: 0.8em;
            color: #6c757d;
            margin-top: 5px;
        }

        .rounds-completed {
            background: #e8f5e9;
            padding: 12px;
            border-radius: 8px;
            margin-top: 15px;
        }

        .round-badge {
            display: inline-block;
            background: #1976d2;
            color: white;
            padding: 3px 10px;
            border-radius: 15px;
            font-size: 0.75em;
            margin: 2px;
        }

        /* Validation Summary Styles */
        .validation-summary {
            background: #f8d7da;
            border-left: 6px solid #dc3545;
            color: #721c24;
            padding: 15px 20px;
            border-radius: 12px;
            margin-bottom: 20px;
        }

        .validation-summary ul {
            margin-left: 20px;
            margin-bottom: 0;
        }

        .field-validation-error {
            color: #dc3545;
            font-size: 0.75em;
            margin-top: 4px;
            display: block;
        }

        /* Table Styles */
        .offers-table-section {
            margin-top: 40px;
            padding-top: 20px;
            border-top: 2px solid #e0e7ff;
        }

        .offers-table-section h3 {
            color: #1e3c72;
            margin-bottom: 15px;
            font-size: 1.2em;
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .offers-table-section h3 i {
            background: #1976d2;
            color: white;
            width: 28px;
            height: 28px;
            border-radius: 8px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
        }

        .offers-grid {
            overflow-x: auto;
            margin-top: 15px;
        }

        .offers-table {
            width: 100%;
            border-collapse: collapse;
            min-width: 800px;
        }

        .offers-table th {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
            padding: 12px;
            font-weight: 600;
            text-align: left;
        }

        .offers-table td {
            padding: 10px 12px;
            border-bottom: 1px solid #e0e7ff;
        }

        .offers-table tr:hover {
            background: #f5f9ff;
        }

        .action-buttons {
            display: flex;
            gap: 5px;
        }

        .btn-sm {
            padding: 5px 12px;
            font-size: 0.85em;
            min-width: auto;
        }

        .offer-link {
            color: #1976d2;
            text-decoration: none;
            font-weight: 500;
        }

        .offer-link:hover {
            text-decoration: underline;
        }

        .edit-mode {
            background: #fff3cd;
            border-left: 4px solid #ffc107;
        }

        .grid-pager {
            padding: 10px;
            background: #f5f9ff;
            text-align: center;
        }

        @media screen and (max-width: 768px) {
            .form-container {
                padding: 20px;
            }

            .header {
                padding: 20px;
            }

            .header h2 {
                font-size: 1.5em;
            }

            .info-grid {
                grid-template-columns: 1fr;
            }

            .button-group {
                flex-direction: column;
            }

            .btn {
                width: 100%;
            }

            .date-picker {
                flex-direction: column;
            }

            .calendar-button {
                padding: 10px;
            }

            .action-buttons {
                flex-direction: column;
            }
        }
    </style>

    <script type="text/javascript">
        function showCalendar(textBoxId) {
            var textBox = document.getElementById(textBoxId);
            if (!textBox) {
                alert('Date field not found');
                return;
            }
            var dateStr = prompt("Enter date (DD-MMM-YYYY format, e.g., 15-Jan-2024):", textBox.value);
            if (dateStr != null && dateStr != "") {
                textBox.value = dateStr;
            }
        }

        function displayFileName(input) {
            if (input.files && input.files[0]) {
                var fileName = input.files[0].name;
                var lblFileName = document.getElementById('<%= lblFileName.ClientID %>');
                if (lblFileName) {
                    lblFileName.innerHTML = 'Selected: ' + fileName;
                }
            }
        }

        function confirmDelete() {
            return confirm('Are you sure you want to delete this offer? This action cannot be undone.');
        }
        
        function validateJoiningDate() {
            var txtJoiningDate = document.getElementById('<%= txtJoiningDate.ClientID %>');
            if (txtJoiningDate && txtJoiningDate.value) {
                var datePattern = /^\d{1,2}-[A-Za-z]{3}-\d{4}$/;
                if (!datePattern.test(txtJoiningDate.value)) {
                    alert('Please enter joining date in DD-MMM-YYYY format (e.g., 15-Jan-2024)');
                    return false;
                }
            }
            return true;
        }
    </script>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="container">
        <div class="header">
            <h2>📄 Add Placement Offer</h2>
            <p>Generate and manage offer letters for selected students</p>
        </div>

        <div class="form-container">
            <!-- Message Panel -->
            <asp:Panel ID="pnlMessage" runat="server" Visible="false" CssClass="message-panel">
                <asp:Label ID="lblMessage" runat="server" />
            </asp:Panel>

            <asp:HiddenField ID="hfStudentID" runat="server" />
            <asp:HiddenField ID="hfDriveID" runat="server" />
            <asp:HiddenField ID="hfOfferID" runat="server" Value="0" />
            <asp:HiddenField ID="hfEditMode" runat="server" Value="false" />

            <!-- Student Selection Panel (shown when no StudentID in query string) -->
            <asp:Panel ID="pnlStudentSelection" runat="server" Visible="false" CssClass="student-info">
                <h3>👨‍🎓 Select Student</h3>
                <div class="form-group">
                    <label class="required">Select Student</label>
                    <asp:DropDownList ID="ddlStudent" runat="server" CssClass="form-control" 
                        AutoPostBack="true" OnSelectedIndexChanged="ddlStudent_SelectedIndexChanged">
                        <asp:ListItem Text="-- Select Student --" Value=""></asp:ListItem>
                    </asp:DropDownList>
                    <span class="hint">Select a student who has completed all selection rounds</span>
                </div>
            </asp:Panel>

            <!-- Student Information Panel -->
            <asp:Panel ID="pnlStudentInfo" runat="server" Visible="false">
                <div class="student-info">
                    <h3>
                        👨‍🎓 Student Details
                        <asp:Label ID="lblSelectionStatus" runat="server" CssClass="selection-badge"></asp:Label>
                    </h3>
                    <div class="info-grid">
                        <div class="info-card">
                            <div class="info-label">Student Name</div>
                            <div class="info-value"><asp:Label ID="lblStudentName" runat="server" /> — <asp:Label ID="lblRegisterNo" runat="server" /></div>
                        </div>
                        <div class="info-card">
                            <div class="info-label">Department</div>
                            <div class="info-value"><asp:Label ID="lblDepartment" runat="server" /></div>
                        </div>
                        <div class="info-card">
                            <div class="info-label">CGPA</div>
                            <div class="info-value"><asp:Label ID="lblCGPA" runat="server" /></div>
                        </div>
                    </div>
                    
                    <!-- Rounds Completed -->
                    <asp:Panel ID="pnlRoundsCompleted" runat="server" Visible="false" CssClass="rounds-completed">
                        <div class="info-label">Rounds Completed</div>
                        <div class="info-value">
                            <asp:Label ID="lblRoundsCompleted" runat="server" />
                        </div>
                    </asp:Panel>
                </div>
            </asp:Panel>

            <!-- Drive Selection -->
            <div class="form-group">
                <label class="required">🏢 Select Drive</label>
                <asp:DropDownList ID="ddlDrive" runat="server" CssClass="form-control" 
                    AutoPostBack="true" OnSelectedIndexChanged="ddlDrive_SelectedIndexChanged">
                    <asp:ListItem Text="-- Select Drive --" Value=""></asp:ListItem>
                </asp:DropDownList>
                <span class="hint">Select the drive for which the student was selected</span>
            </div>

            <!-- Drive Details Panel -->
            <asp:Panel ID="pnlDriveDetails" runat="server" Visible="false" CssClass="student-info" style="margin-top: 0;">
                <h3>🏢 Drive Details</h3>
                <div class="info-grid">
                    <div class="info-card">
                        <div class="info-label">Company</div>
                        <div class="info-value"><asp:Label ID="lblDriveCompany" runat="server" /></div>
                    </div>
                    <div class="info-card">
                        <div class="info-label">Location</div>
                        <div class="info-value"><asp:Label ID="lblDriveLocation" runat="server" /></div>
                    </div>
                    <div class="info-card">
                        <div class="info-label">Package (LPA)</div>
                        <div class="info-value"><asp:Label ID="lblDrivePackage" runat="server" /></div>
                    </div>
                </div>
            </asp:Panel>

            <!-- Designation -->
            <div class="form-group">
                <label class="required">💼 Designation</label>
                <asp:TextBox ID="txtDesignation" runat="server" CssClass="form-control" 
                    placeholder="e.g., Software Engineer, Data Analyst, etc." MaxLength="100" />
            </div>

            <!-- Package -->
            <div class="form-group">
                <label class="required">💰 Package (LPA)</label>
                <asp:TextBox ID="txtPackage" runat="server" CssClass="form-control" 
                    placeholder="e.g., 5.5, 8.0, 12.5" />
                <span class="hint">Annual package in Lakhs Per Annum (LPA)</span>
            </div>

            <!-- Joining Date -->
            <div class="form-group">
                <label>📅 Expected Joining Date</label>
                <div class="date-picker">
                    <asp:TextBox ID="txtJoiningDate" runat="server" CssClass="form-control" 
                        placeholder="DD-MMM-YYYY" />
                    <button type="button" class="calendar-button" onclick="showCalendar('<%= txtJoiningDate.ClientID %>')">📅</button>
                </div>
                <span class="hint">Expected joining date (optional)</span>
            </div>

            <!-- Offer Letter Upload -->
            <div class="form-group">
                <label>📎 Offer Letter (Optional)</label>
                <div class="file-upload-area" onclick="document.getElementById('<%= fuOfferLetter.ClientID %>').click();">
                    <asp:FileUpload ID="fuOfferLetter" runat="server" CssClass="form-control" 
                        style="display: none;" onchange="displayFileName(this)" />
                    <span>📁 Click to upload offer letter</span>
                    <div class="hint">Supported: PDF, JPG, JPEG, PNG. Max: 5MB</div>
                </div>
                <asp:Label ID="lblFileName" runat="server" CssClass="hint" ForeColor="#28a745"></asp:Label>
                <asp:Label ID="lblExistingFile" runat="server" CssClass="hint" ForeColor="#1976d2"></asp:Label>
            </div>

            <!-- Remarks -->
            <div class="form-group">
                <label>📝 Remarks (Optional)</label>
                <asp:TextBox ID="txtRemarks" runat="server" CssClass="form-control" 
                    TextMode="MultiLine" Rows="3" 
                    placeholder="Any additional remarks about the offer..." />
            </div>

            <!-- Buttons -->
            <div class="button-group">
                <asp:Button ID="btnSave" runat="server" Text="✅ Save Offer" 
                    CssClass="btn btn-success" OnClick="btnSave_Click" />
                <asp:Button ID="btnUpdate" runat="server" Text="✏️ Update Offer" 
                    CssClass="btn btn-warning" OnClick="btnUpdate_Click" Visible="false" />
                <asp:Button ID="btnCancelEdit" runat="server" Text="❌ Cancel Edit" 
                    CssClass="btn btn-secondary" OnClick="btnCancelEdit_Click" Visible="false" />
                <asp:Button ID="btnCancel" runat="server" Text="🏠 Back to Dashboard" 
                    CssClass="btn btn-primary" OnClick="btnCancel_Click" />
            </div>

            <!-- Offers List Section -->
            <div class="offers-table-section">
                <h3><i>📋</i> Placement Offers</h3>
                <div class="offers-grid">
                    <asp:GridView ID="gvOffers" runat="server" AutoGenerateColumns="false" 
                        CssClass="offers-table" GridLines="None" ShowHeaderWhenEmpty="true" 
                        EmptyDataText="No offers added yet" AllowPaging="true" PageSize="10"
                        OnPageIndexChanging="gvOffers_PageIndexChanging" OnRowCommand="gvOffers_RowCommand"
                        DataKeyNames="OfferID">
                        <Columns>
                            <asp:BoundField DataField="Company_Name" HeaderText="Company" />
                            <asp:BoundField DataField="Designation" HeaderText="Designation" />
                            <asp:BoundField DataField="Package" HeaderText="Package (LPA)" />
                            <asp:BoundField DataField="OfferDate" HeaderText="Offer Date" />
                            <asp:TemplateField HeaderText="Offer Letter">
                                <ItemTemplate>
                                    <asp:HyperLink ID="hlOfferLetter" runat="server" 
                                        NavigateUrl='<%# Eval("OfferLetterPath") %>' 
                                        Text="View" CssClass="offer-link" 
                                        Target="_blank" Visible='<%# !string.IsNullOrEmpty(Eval("OfferLetterPath").ToString()) %>' />
                                    <asp:Label ID="lblNoLetter" runat="server" Text="Not Uploaded" 
                                        Visible='<%# string.IsNullOrEmpty(Eval("OfferLetterPath").ToString()) %>' />
                                </ItemTemplate>
                            </asp:TemplateField>
                            <asp:TemplateField HeaderText="Actions">
                                <ItemTemplate>
                                    <div class="action-buttons">
                                        <asp:Button ID="btnEdit" runat="server" Text="✏️ Edit" 
                                            CommandName="EditOffer" CommandArgument='<%# Eval("OfferID") %>'
                                            CssClass="btn-sm btn-warning" />
                                        <asp:Button ID="btnDelete" runat="server" Text="🗑️ Delete" 
                                            CommandName="DeleteOffer" CommandArgument='<%# Eval("OfferID") %>'
                                            CssClass="btn-sm btn-danger" OnClientClick="return confirmDelete();" />
                                    </div>
                                </ItemTemplate>
                            </asp:TemplateField>
                        </Columns>
                        <PagerStyle CssClass="grid-pager" HorizontalAlign="Center" />
                    </asp:GridView>
                </div>
            </div>
        </div>
    </div>
</asp:Content>
