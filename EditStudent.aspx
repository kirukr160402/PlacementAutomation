<%@ Page Title="Edit Student" Language="C#" MasterPageFile="~/Department.Master" AutoEventWireup="true" CodeBehind="EditStudent.aspx.cs" Inherits="Placement_Automation.EditStudent" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style type="text/css">
        /* =============================================
           EDIT STUDENT PAGE - LARGER FONTS
           Improved readability with blue theme
        ============================================= */
        
        /* Override any potential overflow */
        .edit-student-wrapper {
            width: 100%;
            max-width: 100%;
            margin: 0;
            padding: 0;
            overflow-x: hidden;
            box-sizing: border-box;
        }

        /* Main container - will fit in MasterPage content area */
        .edit-container {
            width: 100%;
            max-width: 100%;
            margin: 0;
            padding: 0;
            background: transparent;
            box-sizing: border-box;
            overflow-x: hidden;
        }

        /* Form Card */
        .form-card {
            background: white;
            border-radius: 15px;
            box-shadow: 0 2px 10px rgba(0, 0, 0, 0.08);
            overflow: hidden;
            width: 100%;
            box-sizing: border-box;
        }

        /* Header */
        .form-header {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
            padding: 25px 30px;
            text-align: center;
            width: 100%;
            box-sizing: border-box;
        }

        .form-header h2 {
            font-size: 1.8rem;
            margin: 0 0 8px 0;
            font-weight: 600;
        }

        .form-header p {
            font-size: 0.95rem;
            margin: 0;
            opacity: 0.9;
        }

        /* Form Body */
        .form-body {
            padding: 25px;
            background: #ffffff;
            width: 100%;
            box-sizing: border-box;
        }

        /* Back Link */
        .back-link {
            display: inline-block;
            margin-bottom: 20px;
            color: #1976d2;
            text-decoration: none;
            font-weight: 500;
            padding: 8px 16px;
            background: #e3f2fd;
            border-radius: 8px;
            font-size: 0.9rem;
            transition: all 0.2s ease;
        }

        .back-link:hover {
            background: #1976d2;
            color: white;
            text-decoration: none;
        }

        /* Form Sections */
        .form-section {
            background: #f8fafc;
            padding: 20px;
            border-radius: 12px;
            border: 1px solid #e2e8f0;
            margin-bottom: 25px;
            width: 100%;
            box-sizing: border-box;
        }

        .form-section h3 {
            color: #1e293b;
            margin: 0 0 15px 0;
            font-size: 1.2rem;
            font-weight: 600;
            padding-bottom: 10px;
            border-bottom: 2px solid #e2e8f0;
        }

        /* Responsive Grid - 2 columns on desktop, 1 on mobile */
        .row {
            display: grid;
            grid-template-columns: 1fr;
            gap: 15px;
            width: 100%;
            box-sizing: border-box;
            margin-bottom: 15px;
        }

        .row:last-child {
            margin-bottom: 0;
        }

        @media (min-width: 768px) {
            .row {
                grid-template-columns: repeat(2, 1fr);
                gap: 20px;
            }
            
            .row.three-col {
                grid-template-columns: repeat(3, 1fr);
            }
            
            .form-body {
                padding: 30px;
            }
        }

        /* Form Groups */
        .form-group {
            display: flex;
            flex-direction: column;
            width: 100%;
            box-sizing: border-box;
        }

        .form-group label {
            font-weight: 600;
            color: #334155;
            margin-bottom: 8px;
            font-size: 0.9rem;
        }

        .form-control {
            padding: 12px 16px;
            border: 1px solid #cbd5e1;
            border-radius: 8px;
            font-size: 0.95rem;
            transition: all 0.2s ease;
            background: white;
            width: 100%;
            box-sizing: border-box;
            font-family: inherit;
        }

        .form-control:focus {
            border-color: #1976d2;
            outline: none;
            box-shadow: 0 0 0 3px rgba(25, 118, 210, 0.1);
        }

        .form-control:read-only {
            background: #f1f5f9;
            cursor: not-allowed;
        }

        select.form-control {
            cursor: pointer;
        }

        .required::after {
            content: " *";
            color: #dc2626;
            font-weight: bold;
        }

        /* Radio Button List */
        .gender-group {
            display: flex;
            gap: 30px;
            padding: 8px 0;
            flex-wrap: wrap;
        }

        .gender-group input[type="radio"] {
            width: auto;
            margin-right: 6px;
            accent-color: #1976d2;
            transform: scale(1.1);
        }

        .gender-group label {
            font-weight: 500;
            color: #334155;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 6px;
            margin-bottom: 0;
            font-size: 0.9rem;
        }

        /* File Upload */
        .file-area {
            background: #f8fafc;
            padding: 15px;
            border-radius: 10px;
            border: 1px dashed #1976d2;
            text-align: center;
            width: 100%;
            box-sizing: border-box;
        }

        .file-area input[type="file"] {
            padding: 8px 12px;
            background: white;
            border-radius: 8px;
            width: 100%;
            box-sizing: border-box;
            font-size: 0.9rem;
        }

        .current-resume {
            margin-top: 10px;
            padding: 12px 16px;
            background: #e3f2fd;
            border-radius: 10px;
            border-left: 4px solid #1976d2;
            word-break: break-all;
            overflow-wrap: break-word;
            font-size: 0.9rem;
            width: 100%;
            box-sizing: border-box;
        }

        .current-resume a {
            color: #1976d2;
            text-decoration: none;
            font-weight: 600;
        }

        .current-resume a:hover {
            text-decoration: underline;
        }

        .hint {
            font-size: 0.8rem;
            color: #64748b;
            margin-top: 6px;
            display: block;
        }

        /* Button Section */
        .button-section {
            display: flex;
            gap: 15px;
            margin-top: 25px;
            flex-wrap: wrap;
            width: 100%;
            box-sizing: border-box;
        }

        .btn-primary {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
            border: none;
            padding: 12px 28px;
            border-radius: 10px;
            font-size: 0.95rem;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.2s ease;
            font-family: inherit;
        }

        .btn-primary:hover {
            background: linear-gradient(135deg, #002244 0%, #1565c0 100%);
            transform: translateY(-2px);
        }

        .btn-secondary {
            background: #64748b;
            color: white;
            border: none;
            padding: 12px 28px;
            border-radius: 10px;
            font-size: 0.95rem;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.2s ease;
            font-family: inherit;
        }

        .btn-secondary:hover {
            background: #475569;
            transform: translateY(-2px);
        }

        /* Info Note */
        .info-note {
            background: #e3f2fd;
            padding: 12px 18px;
            border-radius: 10px;
            margin-top: 20px;
            border-left: 4px solid #1976d2;
            color: #1e293b;
            font-size: 0.9rem;
            width: 100%;
            box-sizing: border-box;
        }

        /* Dialog Modal */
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
            max-width: 400px;
            padding: 25px;
            text-align: center;
            box-shadow: 0 10px 25px rgba(0, 0, 0, 0.2);
            box-sizing: border-box;
        }

        .dialog-icon {
            font-size: 3rem;
            margin-bottom: 12px;
        }

        .dialog-title {
            font-size: 1.5rem;
            font-weight: 700;
            color: #1e293b;
            margin-bottom: 10px;
        }

        .dialog-message {
            color: #475569;
            margin-bottom: 20px;
            line-height: 1.5;
            font-size: 0.95rem;
        }

        .dialog-buttons {
            display: flex;
            gap: 12px;
            justify-content: center;
        }

        .dialog-btn {
            padding: 10px 24px;
            border: none;
            border-radius: 8px;
            font-weight: 600;
            cursor: pointer;
            font-size: 0.9rem;
        }

        .dialog-btn-success {
            background: #10b981;
            color: white;
        }

        .dialog-btn-danger {
            background: #ef4444;
            color: white;
        }

        .dialog-btn:hover {
            opacity: 0.9;
            transform: translateY(-1px);
        }

        /* Responsive adjustments */
        @media (max-width: 768px) {
            .form-header h2 {
                font-size: 1.5rem;
            }
            
            .form-body {
                padding: 20px;
            }
            
            .form-section {
                padding: 15px;
            }
            
            .form-section h3 {
                font-size: 1.1rem;
            }
            
            .button-section {
                flex-direction: column;
            }
            
            .btn-primary, .btn-secondary {
                width: 100%;
                text-align: center;
            }
            
            .gender-group {
                gap: 20px;
            }
        }

        @media (max-width: 480px) {
            .form-header {
                padding: 18px 20px;
            }
            
            .form-header h2 {
                font-size: 1.3rem;
            }
            
            .form-body {
                padding: 15px;
            }
            
            .form-control {
                padding: 10px 12px;
                font-size: 0.9rem;
            }
            
            .form-group label {
                font-size: 0.85rem;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <!-- Message Dialog -->
    <div id="messageDialog" class="dialog-overlay">
        <div class="dialog-box">
            <div class="dialog-icon" id="msgDialogIcon">✅</div>
            <div class="dialog-title" id="msgDialogTitle">Success</div>
            <div class="dialog-message" id="msgDialogMessage">Student updated successfully!</div>
            <div class="dialog-buttons">
                <button type="button" class="dialog-btn dialog-btn-success" id="msgDialogOkBtn" onclick="hideMessageDialog()">OK</button>
            </div>
        </div>
    </div>

    <div class="edit-student-wrapper">
        <div class="edit-container">
            <div class="form-card">
                <div class="form-header">
                    <h2>✏️ Edit Student Record</h2>
                    <p>Update student information for placement records</p>
                </div>

                <div class="form-body">
                    <!-- Back Link -->
                    <a href="DepartmentDashboard.aspx" class="back-link">← Back to Dashboard</a>

                    <asp:HiddenField ID="hfStudentID" runat="server" />

                    <!-- Personal Information Section -->
                    <div class="form-section">
                        <h3>📋 Personal Information</h3>
                        
                        <div class="row">
                            <div class="form-group">
                                <label><span class="required">Full Name</span></label>
                                <asp:TextBox ID="txtStudentName" runat="server" CssClass="form-control" placeholder="Enter full name"></asp:TextBox>
                            </div>

                            <div class="form-group">
                                <label><span class="required">Register Number</span></label>
                                <asp:TextBox ID="txtRegisterNo" runat="server" CssClass="form-control" placeholder="e.g., 2023CS001"></asp:TextBox>
                            </div>
                        </div>

                        <div class="row">
                            <div class="form-group">
                                <label><span class="required">Roll Number</span></label>
                                <asp:TextBox ID="txtRollNo" runat="server" CssClass="form-control" placeholder="e.g., 23CS001"></asp:TextBox>
                            </div>

                            <div class="form-group">
                                <label><span class="required">Gender</span></label>
                                <div class="gender-group">
                                    <asp:RadioButtonList ID="RBGender" runat="server" 
                                        RepeatDirection="Horizontal" RepeatLayout="Flow">
                                        <asp:ListItem Value="Male">👨 Male</asp:ListItem>
                                        <asp:ListItem Value="Female">👩 Female</asp:ListItem>
                                    </asp:RadioButtonList>
                                </div>
                            </div>
                        </div>

                        <div class="row">
                            <div class="form-group">
                                <label><span class="required">Contact Number</span></label>
                                <asp:TextBox ID="txtContactNo" runat="server" CssClass="form-control" placeholder="10-digit mobile number" MaxLength="10"></asp:TextBox>
                            </div>

                            <div class="form-group">
                                <label><span class="required">E-Mail ID</span></label>
                                <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" placeholder="student@example.com"></asp:TextBox>
                                <span class="hint">Enter a valid email address</span>
                            </div>
                        </div>

                        <div class="row">
                            <div class="form-group">
                                <label><span class="required">Aadhar Number</span></label>
                                <asp:TextBox ID="txtAadharNo" runat="server" CssClass="form-control" placeholder="12-digit Aadhar number" MaxLength="12"></asp:TextBox>
                            </div>

                            <div class="form-group">
                                <label><span class="required">Community</span></label>
                                <asp:DropDownList ID="ddlCommunity" runat="server" CssClass="form-control">
                                    <asp:ListItem Text="-- Select Community --" Value="" />
                                    <asp:ListItem Text="General" Value="General" />
                                    <asp:ListItem Text="BC" Value="BC" />
                                    <asp:ListItem Text="MBC/DNC" Value="MBC/DNC" />
                                    <asp:ListItem Text="OBC" Value="OBC" />
                                    <asp:ListItem Text="SC" Value="SC" />
                                    <asp:ListItem Text="ST" Value="ST" />
                                    <asp:ListItem Text="Others" Value="Others" />
                                </asp:DropDownList>
                            </div>
                        </div>
                    </div>

                    <!-- Academic Information Section -->
                    <div class="form-section">
                        <h3>🎓 Academic Information</h3>
                        
                        <div class="row three-col">
                            <div class="form-group">
                                <label><span class="required">Course</span></label>
                                <asp:DropDownList ID="ddlCourse" runat="server" CssClass="form-control">
                                    <asp:ListItem Text="-- Select Course --" Value="" />
                                    <asp:ListItem Text="UG" Value="UG" />
                                    <asp:ListItem Text="PG" Value="PG" />
                                </asp:DropDownList>
                            </div>

                            <div class="form-group">
                                <label><span class="required">Department</span></label>
                                <asp:DropDownList ID="ddlDepartment" runat="server" CssClass="form-control">
                                    <asp:ListItem Text="-- Select Department --" Value="" />
                                    <asp:ListItem Text="Computer Science" Value="Computer Science" />
                                    <asp:ListItem Text="Biochemistry" Value="Biochemistry" />
                                    <asp:ListItem Text="Microbiology" Value="Microbiology" />
                                    <asp:ListItem Text="English" Value="English" />
                                    <asp:ListItem Text="Commerce(PA)" Value="Commerce(PA)" />
                                </asp:DropDownList>
                            </div>

                            <div class="form-group">
                                <label><span class="required">Year</span></label>
                                <asp:DropDownList ID="ddlYear" runat="server" CssClass="form-control">
                                    <asp:ListItem Text="-- Select Year --" Value="" />
                                    <asp:ListItem Text="1st Year" Value="1" />
                                    <asp:ListItem Text="2nd Year" Value="2" />
                                    <asp:ListItem Text="3rd Year" Value="3" />
                                </asp:DropDownList>
                            </div>
                        </div>

                        <div class="row three-col">
                            <div class="form-group">
                                <label>Batch</label>
                                <asp:DropDownList ID="ddlBatch" runat="server" CssClass="form-control">
                                    <asp:ListItem Text="-- Select Batch --" Value="" />
                                    <asp:ListItem Text="2023-2026" Value="2023-2026" />
                                    <asp:ListItem Text="2024-2027" Value="2024-2027" />
                                    <asp:ListItem Text="2025-2028" Value="2025-2028" />
                                </asp:DropDownList>
                            </div>

                            <div class="form-group">
                                <label>10th Percentage</label>
                                <asp:TextBox ID="txt10thPercent" runat="server" CssClass="form-control" placeholder="e.g., 85.5"></asp:TextBox>
                            </div>

                            <div class="form-group">
                                <label>12th Percentage</label>
                                <asp:TextBox ID="txt12thPercent" runat="server" CssClass="form-control" placeholder="e.g., 88.5"></asp:TextBox>
                            </div>
                        </div>

                        <div class="row three-col">
                            <div class="form-group">
                                <label>CGPA</label>
                                <asp:TextBox ID="txtCGPA" runat="server" CssClass="form-control" placeholder="e.g., 8.5"></asp:TextBox>
                            </div>

                            <div class="form-group">
                                <label>Backlogs</label>
                                <asp:TextBox ID="txtBacklogs" runat="server" CssClass="form-control" Text="0"></asp:TextBox>
                            </div>
                        </div>
                    </div>

                    <!-- Resume Section -->
                    <div class="form-section">
                        <h3>📄 Resume / CV</h3>
                        
                        <div class="form-group">
                            <label>Current Resume</label>
                            <asp:Label ID="lblCurrentResume" runat="server" CssClass="current-resume" Text="No resume uploaded"></asp:Label>
                        </div>

                        <div class="form-group">
                            <label>Update Resume (Optional)</label>
                            <div class="file-area">
                                <asp:FileUpload ID="fuResume" runat="server" accept=".pdf,.doc,.docx" />
                                <span class="hint">Supported formats: PDF, DOC, DOCX. Max size: 5MB. Leave empty to keep existing resume.</span>
                            </div>
                        </div>
                    </div>

                    <!-- Button Section -->
                    <div class="button-section">
                        <asp:Button ID="btnUpdate" runat="server" CssClass="btn-primary" Text="Update Student" OnClick="btnUpdate_Click" />
                        <asp:Button ID="btnCancel" runat="server" CssClass="btn-secondary" Text="Cancel" OnClick="btnCancel_Click" CausesValidation="false" />
                    </div>

                    <!-- Info Note -->
                    <div class="info-note">
                        ℹ️ <strong>Note:</strong> Fields marked with <span style="color: #dc2626; font-weight: bold;">*</span> are required. All student information will be updated in the placement database.
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script type="text/javascript">
        function showSuccessDialog(message) {
            var dialog = document.getElementById('messageDialog');
            if (dialog) {
                document.getElementById('msgDialogIcon').innerHTML = '✅';
                document.getElementById('msgDialogTitle').innerHTML = 'Success!';
                document.getElementById('msgDialogMessage').innerHTML = message;
                dialog.style.display = 'flex';
            }
        }

        function showErrorDialog(message) {
            var dialog = document.getElementById('messageDialog');
            if (dialog) {
                document.getElementById('msgDialogIcon').innerHTML = '❌';
                document.getElementById('msgDialogTitle').innerHTML = 'Error!';
                document.getElementById('msgDialogMessage').innerHTML = message;
                dialog.style.display = 'flex';
            }
        }

        function hideMessageDialog() {
            var dialog = document.getElementById('messageDialog');
            if (dialog) {
                dialog.style.display = 'none';
                window.location.href = 'DepartmentDashboard.aspx';
            }
        }

        if (typeof window !== 'undefined') {
            window.onclick = function(event) {
                var dialog = document.getElementById('messageDialog');
                if (dialog && event.target == dialog) {
                    dialog.style.display = 'none';
                }
            };
        }
    </script>
</asp:Content>