<%@ Page Title="Add Student" Language="C#" MasterPageFile="~/Department.Master" AutoEventWireup="true" CodeBehind="AddStudent.aspx.cs" Inherits="Placement_Automation.AddStudent" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style type="text/css">
        /* Form container */
        .form-container {
            max-width: 1000px;
            width: 100%;
            background: white;
            border-radius: 20px;
            box-shadow: 0 20px 60px rgba(0, 0, 0, 0.3);
            overflow: hidden;
            margin: 0 auto;
        }

        /* Header with blue gradient */
        .form-header {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
            padding: 30px 40px;
            text-align: center;
        }

        .form-header h2 {
            font-size: 2.2em;
            margin-bottom: 10px;
            font-weight: 600;
        }

        .form-header p {
            font-size: 1.1em;
            opacity: 0.9;
        }

        /* Form body */
        .form-body {
            padding: 40px;
            background: #ffffff;
        }

        /* Tabs */
        .tab-container {
            background: #f5f9ff;
            padding: 15px 20px 0 20px;
            border-bottom: 2px solid #e0e7ff;
            margin-bottom: 25px;
        }

        .tab-buttons {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
        }

        .tab-btn {
            padding: 12px 25px;
            border: none;
            background: white;
            color: #1e3c72;
            font-weight: 600;
            border-radius: 30px 30px 0 0;
            cursor: pointer;
            transition: all 0.3s ease;
            border: 2px solid #e0e7ff;
            border-bottom: none;
            font-size: 0.95em;
        }

        .tab-btn.active {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
            transform: translateY(-2px);
        }

        .tab-content {
            display: none;
        }

        .tab-content.active {
            display: block;
        }

        /* Message styles */
        .msg {
            padding: 15px 20px;
            border-radius: 12px;
            margin-bottom: 30px;
            display: flex;
            align-items: center;
            animation: slideDown 0.5s ease;
            position: relative;
            font-weight: 500;
        }

        .msg.success {
            background: #d4edda;
            border-left: 6px solid #28a745;
            color: #155724;
        }

        .msg.error {
            background: #f8d7da;
            border-left: 6px solid #dc3545;
            color: #721c24;
        }

        @keyframes slideDown {
            from {
                opacity: 0;
                transform: translateY(-20px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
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

        /* Simple Dialog Box */
        .dialog-overlay {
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

        .dialog-box {
            background: white;
            border-radius: 15px;
            width: 90%;
            max-width: 500px;
            padding: 25px;
            text-align: center;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.2);
            animation: dialogPop 0.2s ease;
        }

        @keyframes dialogPop {
            from {
                transform: scale(0.9);
                opacity: 0;
            }
            to {
                transform: scale(1);
                opacity: 1;
            }
        }

        .dialog-icon {
            font-size: 3.5em;
            margin-bottom: 15px;
        }

        .dialog-title {
            font-size: 1.5em;
            font-weight: 700;
            color: #1e3c72;
            margin-bottom: 10px;
        }

        .dialog-message {
            color: #666;
            margin-bottom: 25px;
            line-height: 1.5;
            font-size: 1em;
            white-space: pre-line;
            text-align: left;
            max-height: 400px;
            overflow-y: auto;
        }

        .dialog-buttons {
            display: flex;
            gap: 10px;
            justify-content: center;
        }

        .dialog-btn {
            padding: 10px 30px;
            border: none;
            border-radius: 8px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.2s ease;
            font-size: 1em;
            min-width: 120px;
        }

        .dialog-btn-primary {
            background: #1976d2;
            color: white;
        }

        .dialog-btn-primary:hover {
            background: #1565c0;
        }

        .dialog-btn-success {
            background: #28a745;
            color: white;
        }

        .dialog-btn-success:hover {
            background: #218838;
        }

        .dialog-btn-error {
            background: #dc3545;
            color: white;
        }

        .dialog-btn-error:hover {
            background: #c82333;
        }

        .dialog-btn-secondary {
            background: #6c757d;
            color: white;
        }

        /* Form grid */
        .form-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 25px;
        }

        @media screen and (max-width: 768px) {
            .form-grid {
                grid-template-columns: 1fr;
                gap: 20px;
            }
            
            .form-body {
                padding: 25px;
            }
            
            .form-header {
                padding: 25px 20px;
            }
            
            .form-header h2 {
                font-size: 1.8em;
            }
        }

        /* Form field styles */
        .field-group {
            display: flex;
            flex-direction: column;
        }

        .field-group label {
            font-weight: 600;
            color: #1e3c72;
            margin-bottom: 8px;
            font-size: 0.95em;
            display: flex;
            align-items: center;
        }

        .field-group label i {
            color: #1976d2;
            margin-right: 8px;
            font-style: normal;
            font-weight: 500;
        }

        .field-group input,
        .field-group select {
            padding: 12px 16px;
            border: 2px solid #e0e7ff;
            border-radius: 12px;
            font-size: 1em;
            transition: all 0.3s ease;
            background: white;
            width: 100%;
            outline: none;
            box-sizing: border-box;
        }

        .field-group input:focus,
        .field-group select:focus {
            border-color: #1976d2;
            box-shadow: 0 0 0 4px rgba(25, 118, 210, 0.1);
        }

        .field-group input[readonly] {
            background: #f5f5f5;
            cursor: not-allowed;
        }

        /* Radio Button List Styling */
        .gender-radio-list {
            display: flex;
            gap: 30px;
            padding: 8px 0;
            margin: 0;
        }

        .gender-radio-list input[type="radio"] {
            width: auto;
            margin-right: 5px;
            cursor: pointer;
            accent-color: #1976d2;
            transform: scale(1.1);
        }

        /* Full width fields */
        .full-width {
            grid-column: 1 / -1;
        }

        /* Button section */
        .button-section {
            margin-top: 35px;
            display: flex;
            gap: 20px;
            align-items: center;
            flex-wrap: wrap;
        }

        .btn-primary {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
            border: none;
            padding: 15px 40px;
            border-radius: 50px;
            font-size: 1.1em;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            flex: 1;
            min-width: 200px;
        }

        .btn-primary:hover {
            background: linear-gradient(135deg, #002244 0%, #1565c0 100%);
            transform: translateY(-2px);
        }

        .btn-secondary {
            background: white;
            color: #1976d2;
            border: 2px solid #1976d2;
            padding: 15px 30px;
            border-radius: 50px;
            font-size: 1em;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            text-align: center;
            min-width: 150px;
        }

        .btn-secondary:hover {
            background: #e3f2fd;
            transform: translateY(-2px);
        }

        .btn-success {
            background: linear-gradient(135deg, #28a745 0%, #34ce57 100%);
            color: white;
            border: none;
            padding: 15px 40px;
            border-radius: 50px;
            font-size: 1.1em;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            flex: 1;
            min-width: 200px;
        }

        .btn-success:hover {
            background: linear-gradient(135deg, #218838 0%, #28a745 100%);
            transform: translateY(-2px);
        }

        /* Excel Upload Area */
        .excel-upload-area {
            border: 2px dashed #1976d2;
            padding: 40px;
            text-align: center;
            border-radius: 12px;
            background: #f8fafc;
            cursor: pointer;
            transition: all 0.3s ease;
            margin-bottom: 20px;
        }

        .excel-upload-area:hover {
            background: #e3f2fd;
            border-color: #003366;
        }

        .excel-upload-area i {
            font-size: 3em;
            color: #1976d2;
        }

        /* Template Download */
        .template-link {
            text-align: center;
            margin-top: 15px;
        }

        .template-link a {
            color: #1976d2;
            text-decoration: none;
            font-weight: 600;
        }

        .template-link a:hover {
            text-decoration: underline;
        }

        .field-note {
            background: #e3f2fd;
            border-radius: 30px;
            padding: 10px 20px;
            font-size: 0.9em;
            color: #003366;
            margin-top: 30px;
        }

        .required::after {
            content: " *";
            color: #dc3545;
            font-weight: bold;
        }

        .hint {
            font-size: 0.75em;
            color: #6c757d;
            margin-top: 5px;
        }

        .dept-info {
            background: #e3f2fd;
            padding: 10px 15px;
            border-radius: 8px;
            margin-bottom: 15px;
            color: #003366;
            font-weight: 500;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="form-container">
        <div class="form-header">
            <h2>🎓 Student Registration</h2>
            <p>Department Coordinator - Student Registration Portal</p>
        </div>

        <!-- Tab Navigation -->
        <div class="tab-container">
            <div class="tab-buttons">
                <button type="button" id="tabSingle" class="tab-btn active" onclick="switchTab('single')">📝 Add Single Student</button>
                <button type="button" id="tabExcel" class="tab-btn" onclick="switchTab('excel')">📊 Import from Excel</button>
            </div>
        </div>

        <div class="form-body">
            <asp:HiddenField ID="hfActiveTab" runat="server" Value="single" />

            <!-- Department Info -->
            <div class="dept-info">
                <i>🏛️</i> Your Department: <strong><asp:Label ID="lblDepartment" runat="server"></asp:Label></strong>
                <span style="margin-left: 15px;">You can only add students from your department.</span>
            </div>

            <!-- Tab 1: Single Student Registration -->
            <div id="tabSingleContent" class="tab-content active">
                <div class="form-grid">
                    <!-- Student Name -->
                    <div class="field-group">
                        <label><i>👤</i> <span class="required">Full Name</span></label>
                        <asp:TextBox ID="txtStudentName" runat="server" placeholder="Enter your full name"></asp:TextBox>
                        <asp:RequiredFieldValidator ID="rfvStudentName" runat="server" 
                            ControlToValidate="txtStudentName" ErrorMessage="Student Name is required"
                            Display="None" ValidationGroup="AddStud" SetFocusOnError="true"></asp:RequiredFieldValidator>
                    </div>

                    <!-- Register Number -->
                    <div class="field-group">
                        <label><i>🔢</i> <span class="required">Register Number</span></label>
                        <asp:TextBox ID="txtRegisterNo" runat="server" placeholder="e.g., 2023CS001"></asp:TextBox>
                        <asp:RequiredFieldValidator ID="rfvRegisterNo" runat="server" 
                            ControlToValidate="txtRegisterNo" ErrorMessage="Register Number is required" ValidationGroup="AddStud"
                            Display="None" SetFocusOnError="true"></asp:RequiredFieldValidator>
                    </div>

                    <!-- Roll Number -->
                    <div class="field-group">
                        <label><i>📌</i> <span class="required">Roll Number</span></label>
                        <asp:TextBox ID="txtRollNo" runat="server" placeholder="e.g., 23CS001"></asp:TextBox>
                        <asp:RequiredFieldValidator ID="rfvRollNo" runat="server" ValidationGroup="AddStud"
                            ControlToValidate="txtRollNo" ErrorMessage="Roll Number is required"
                            Display="None" SetFocusOnError="true"></asp:RequiredFieldValidator>
                    </div>
                    
                    <!-- Gender -->
                    <div class="field-group">
                        <label><i>⚥</i> <span class="required">Gender</span></label>
                        <asp:RadioButtonList ID="RBGender" runat="server" RepeatDirection="Horizontal" RepeatLayout="Flow" CssClass="gender-radio-list">
                            <asp:ListItem Value="Male">Male</asp:ListItem>
                            <asp:ListItem Value="Female">Female</asp:ListItem>
                        </asp:RadioButtonList>
                        <asp:RequiredFieldValidator ID="rfvGender" runat="server" 
                            ControlToValidate="RBGender" ErrorMessage="Gender is required" ValidationGroup="AddStud"
                            Display="None" SetFocusOnError="true"></asp:RequiredFieldValidator>
                    </div>
                    
                    <!-- Course -->
                    <div class="field-group">
                        <label><i>🏛️</i> <span class="required">Course</span></label>
                        <asp:DropDownList ID="ddlCourse" runat="server">
                            <asp:ListItem Text="-- Select Course --" Value="" />
                            <asp:ListItem Text="UG" Value="UG" />
                            <asp:ListItem Text="PG" Value="PG" />
                        </asp:DropDownList>
                        <asp:RequiredFieldValidator ID="rfvCourse" runat="server" 
                            ControlToValidate="ddlCourse" ErrorMessage="Course is required" ValidationGroup="AddStud"
                            Display="None" SetFocusOnError="true" InitialValue=""></asp:RequiredFieldValidator>
                    </div>

                    <!-- Department (Readonly - Auto-filled from session) -->
                    <div class="field-group">
                        <label><i>🏢</i> <span class="required">Department</span></label>
                        <asp:TextBox ID="txtDepartment" runat="server" ReadOnly="true" CssClass="form-control"></asp:TextBox>
                    </div>

                    <!-- Year -->
                    <div class="field-group">
                        <label><i>📅</i> <span class="required">Year</span></label>
                        <asp:DropDownList ID="ddlYear" runat="server">
                            <asp:ListItem Text="-- Select Year --" Value="" />
                            <asp:ListItem Text="1st Year" Value="1" />
                            <asp:ListItem Text="2nd Year" Value="2" />
                            <asp:ListItem Text="3rd Year" Value="3" />
                        </asp:DropDownList>
                        <asp:RequiredFieldValidator ID="rfvYear" runat="server" 
                            ControlToValidate="ddlYear" ErrorMessage="Year is required" ValidationGroup="AddStud"
                            Display="None" SetFocusOnError="true" InitialValue=""></asp:RequiredFieldValidator>
                    </div>

                    <!-- Batch -->
                    <div class="field-group">
                        <label><i>⏳</i> Batch</label>
                        <asp:DropDownList ID="ddlBatch" runat="server">
                            <asp:ListItem Text="-- Select Batch --" Value="" />
                            <asp:ListItem Text="2023-2026" Value="2023-2026" />
                            <asp:ListItem Text="2024-2027" Value="2024-2027" />
                            <asp:ListItem Text="2025-2028" Value="2025-2028" />
                        </asp:DropDownList>
                    </div>

                    <!-- Contact Number -->
                    <div class="field-group">
                        <label><i>📞</i> <span class="required">Contact Number</span></label>
                        <asp:TextBox ID="txtContactNo" runat="server" placeholder="10-digit mobile number" MaxLength="10"></asp:TextBox>
                        <asp:RequiredFieldValidator ID="rfvContactNo" runat="server" ValidationGroup="AddStud"
                            ControlToValidate="txtContactNo" ErrorMessage="Contact Number is required"
                            Display="None" SetFocusOnError="true"></asp:RequiredFieldValidator>
                        <asp:RegularExpressionValidator ID="revContactNo" runat="server" 
                            ControlToValidate="txtContactNo" ErrorMessage="Contact Number must be exactly 10 digits"
                            ValidationExpression="^\d{10}$" Display="None"></asp:RegularExpressionValidator>
                        <span class="hint">Enter 10 digits only</span>
                    </div>
                    
                    <!-- E-mail Id -->
                    <div class="field-group">
                        <label><i>📧</i> <span class="required">E-Mail ID</span></label>
                        <asp:TextBox ID="txtEmail" runat="server" placeholder="Enter a valid email id"></asp:TextBox>
                        <asp:RequiredFieldValidator ID="rfvEmail" runat="server" 
                            ControlToValidate="txtEmail" ErrorMessage="Email ID is required" ValidationGroup="AddStud"
                            Display="None" SetFocusOnError="true"></asp:RequiredFieldValidator>
                    </div>

                    <!-- Aadhar Number -->
                    <div class="field-group">
                        <label><i>🆔</i> <span class="required">Aadhar Number</span></label>
                        <asp:TextBox ID="txtAadharNo" runat="server" placeholder="12-digit Aadhar number" MaxLength="12"></asp:TextBox>
                        <asp:RequiredFieldValidator ID="rfvAadharNo" runat="server" ValidationGroup="AddStud"
                            ControlToValidate="txtAadharNo" ErrorMessage="Aadhar Number is required"
                            Display="None" SetFocusOnError="true"></asp:RequiredFieldValidator>
                        <asp:RegularExpressionValidator ID="revAadharNo" runat="server" 
                            ControlToValidate="txtAadharNo" ErrorMessage="Aadhar Number must be exactly 12 digits"
                            ValidationExpression="^\d{12}$" Display="None"></asp:RegularExpressionValidator>
                    </div>

                    <!-- Community -->
                    <div class="field-group">
                        <label><i>👥</i> <span class="required">Community</span></label>
                        <asp:DropDownList ID="ddlCommunity" runat="server">
                            <asp:ListItem Text="-- Select Community --" Value="" />
                            <asp:ListItem Text="General" Value="General" />
                            <asp:ListItem Text="BC" Value="BC" />
                            <asp:ListItem Text="MBC/DNC" Value="MBC/DNC" />
                            <asp:ListItem Text="OBC" Value="OBC" />
                            <asp:ListItem Text="SC" Value="SC" />
                            <asp:ListItem Text="ST" Value="ST" />
                            <asp:ListItem Text="Others" Value="Others" />
                        </asp:DropDownList>
                        <asp:RequiredFieldValidator ID="rfvCommunity" runat="server" 
                            ControlToValidate="ddlCommunity" ErrorMessage="Community is required" ValidationGroup="AddStud"
                            Display="None" SetFocusOnError="true" InitialValue=""></asp:RequiredFieldValidator>
                    </div>

                    <!-- 10th Percentage -->
                    <div class="field-group">
                        <label><i>📊</i> 10th Percentage</label>
                        <asp:TextBox ID="txt10thPercent" runat="server" placeholder="e.g., 85.5"></asp:TextBox>
                        <asp:RangeValidator ID="rv10thPercent" runat="server" 
                            ControlToValidate="txt10thPercent" ErrorMessage="10th Percentage must be between 0 and 100"
                            Type="Double" MinimumValue="0" MaximumValue="100" Display="None"></asp:RangeValidator>
                    </div>

                    <!-- 12th Percentage -->
                    <div class="field-group">
                        <label><i>📈</i> 12th Percentage</label>
                        <asp:TextBox ID="txt12thPercent" runat="server" placeholder="e.g., 88.5"></asp:TextBox>
                        <asp:RangeValidator ID="rv12thPercent" runat="server" 
                            ControlToValidate="txt12thPercent" ErrorMessage="12th Percentage must be between 0 and 100"
                            Type="Double" MinimumValue="0" MaximumValue="100" Display="None"></asp:RangeValidator>
                    </div>

                    <!-- CGPA -->
                    <div class="field-group">
                        <label><i>⭐</i> CGPA</label>
                        <asp:TextBox ID="txtCGPA" runat="server" placeholder="e.g., 8.5"></asp:TextBox>
                        <asp:RangeValidator ID="rvCGPA" runat="server" 
                            ControlToValidate="txtCGPA" ErrorMessage="CGPA must be between 0 and 10"
                            Type="Double" MinimumValue="0" MaximumValue="10" Display="None"></asp:RangeValidator>
                    </div>

                    <!-- Number of Backlogs -->
                    <div class="field-group">
                        <label><i>⚠️</i> Backlogs</label>
                        <asp:TextBox ID="txtBacklogs" runat="server" Text="0" placeholder="0"></asp:TextBox>
                    </div>

                    <!-- Resume Upload -->
                    <div class="field-group full-width">
                        <label><i>📎</i> <span class="required">Upload Resume (PDF only)</span></label>
                        <asp:FileUpload ID="fuResume" runat="server" accept=".pdf" />
                        <asp:RequiredFieldValidator ID="rfvResume" runat="server" 
                            ControlToValidate="fuResume" ErrorMessage="Resume file is required" ValidationGroup="AddStud"
                            Display="None" SetFocusOnError="true"></asp:RequiredFieldValidator>
                        <span class="hint">Maximum file size: 5MB, PDF format only. File will be saved as RollNumber.pdf</span>
                    </div>
                </div>

                <div class="button-section">
                    <asp:Button ID="btnAddStudent" runat="server" CssClass="btn-primary" Text="Register Student" ValidationGroup="AddStud" OnClick="btnAddStudent_Click" />
                    <asp:Button ID="btnReset" runat="server" CssClass="btn-secondary" Text="Reset Form" OnClientClick="return confirmReset();" CausesValidation="false" />
                </div>
            </div>

            <!-- Tab 2: Excel Import -->
            <!-- Tab 2: Excel Import -->
<!-- Tab 2: Excel Import -->
<div id="tabExcelContent" class="tab-content">
    <div class="excel-upload-area" onclick="document.getElementById('<%= fuExcel.ClientID %>').click();">
        <i>📊</i>
        <h3>Click or Drag to Upload CSV File</h3>
        <p>Supported format: .csv (Comma Separated Values)</p>
        <p style="font-size: 0.85em; margin-top: 10px; color: #dc3545;">
            ⚠️ Important: Save Excel file as "CSV (Comma delimited)" format
        </p>
    </div>
    
    <asp:FileUpload ID="fuExcel" runat="server" accept=".csv" style="display: none;" />
    
    <!-- Show selected file name -->
    <div id="selectedFileName" style="text-align: center; margin-top: 10px; font-size: 0.85em; color: #28a745;"></div>
    
    <div class="template-link">
        <a href="#" onclick="downloadTemplate(); return false;">📥 Download CSV Template</a>
        <span style="margin-left: 15px; font-size: 0.85em; color: #666;">(Open in Excel, fill data, save as CSV)</span>
    </div>

    <div class="button-section">
        <asp:Button ID="btnImportExcel" runat="server" CssClass="btn-success" Text="Import Students" OnClick="btnImportExcel_Click" />
        <asp:Button ID="btnClearExcel" runat="server" CssClass="btn-secondary" Text="Clear" OnClick="btnClearExcel_Click" CausesValidation="false" />
    </div>
</div>

    <!-- Simple Dialog -->
    <div id="simpleDialog" class="dialog-overlay">
        <div class="dialog-box">
            <div class="dialog-icon" id="dialogIcon">✅</div>
            <div class="dialog-title" id="dialogTitle">Success</div>
            <div class="dialog-message" id="dialogMessage"></div>
            <div class="dialog-buttons">
                <button type="button" class="dialog-btn dialog-btn-primary" id="dialogOkBtn" onclick="hideDialog()">OK</button>
            </div>
        </div>
    </div>

    <script type="text/javascript">
        function switchTab(tabName) {
            var tabSingle = document.getElementById('tabSingle');
            var tabExcel = document.getElementById('tabExcel');
            var tabSingleContent = document.getElementById('tabSingleContent');
            var tabExcelContent = document.getElementById('tabExcelContent');
            var hfActiveTab = document.getElementById('<%= hfActiveTab.ClientID %>');
            
            tabSingle.classList.remove('active');
            tabExcel.classList.remove('active');
            tabSingleContent.classList.remove('active');
            tabExcelContent.classList.remove('active');
            
            if (tabName === 'single') {
                tabSingle.classList.add('active');
                tabSingleContent.classList.add('active');
                if (hfActiveTab) hfActiveTab.value = 'single';
            } else {
                tabExcel.classList.add('active');
                tabExcelContent.classList.add('active');
                if (hfActiveTab) hfActiveTab.value = 'excel';
            }
        }

        function showSuccessDialog(message) {
            document.getElementById('dialogIcon').innerHTML = '✅';
            document.getElementById('dialogTitle').innerHTML = 'Success!';
            document.getElementById('dialogMessage').innerHTML = message;
            document.getElementById('dialogOkBtn').className = 'dialog-btn dialog-btn-success';
            document.getElementById('simpleDialog').style.display = 'flex';
        }

        function showErrorDialog(message) {
            document.getElementById('dialogIcon').innerHTML = '❌';
            document.getElementById('dialogTitle').innerHTML = 'Error!';
            document.getElementById('dialogMessage').innerHTML = message;
            document.getElementById('dialogOkBtn').className = 'dialog-btn dialog-btn-error';
            document.getElementById('simpleDialog').style.display = 'flex';
        }

        function hideDialog() {
            document.getElementById('simpleDialog').style.display = 'none';
        }

        function confirmReset() {
            return confirm('Are you sure you want to reset the form? All entered data will be lost.');
        }

       function downloadTemplate() {
    // CSV headers matching database columns
    var headers = ['FullName', 'Register_No', 'Roll_No', 'Gender', 'Course', 'Year', 'Contact_No', 'Email', 'Aadhar_No', 'Community', 'Batch', '10th_Percentage', '12th_Percentage', 'CGPA', 'No_of_Backlogs'];
    
    // Sample data row
    var sampleRow = ['John Doe', '2023CS001', '23CS001', 'Male', 'UG', '3', '9876543210', 'john.doe@example.com', '123456789012', 'General', '2023-2026', '85.5', '88.5', '8.5', '0'];
    
    // Create CSV content
    var csvRows = [];
    csvRows.push(headers.join(','));
    csvRows.push(sampleRow.join(','));
    
    var csvContent = csvRows.join('\n');
    
    // Add BOM for UTF-8 encoding to handle special characters
    var blob = new Blob(["\uFEFF" + csvContent], { type: 'text/csv;charset=utf-8;' });
    var url = URL.createObjectURL(blob);
    var a = document.createElement('a');
    a.href = url;
    a.download = 'student_template.csv';
    document.body.appendChild(a);
    a.click();
    document.body.removeChild(a);
    URL.revokeObjectURL(url);
}

        // Restore tab on postback
       // Show selected file name
document.addEventListener('DOMContentLoaded', function() {
    var fileUpload = document.getElementById('<%= fuExcel.ClientID %>');
    if (fileUpload) {
        fileUpload.addEventListener('change', function() {
            var fileNameDiv = document.getElementById('selectedFileName');
            if (this.files && this.files.length > 0) {
                fileNameDiv.innerHTML = '✅ Selected: ' + this.files[0].name;
                fileNameDiv.style.color = '#28a745';
            } else {
                fileNameDiv.innerHTML = '';
            }
        });
    }
});
        
    </script>
</asp:Content>