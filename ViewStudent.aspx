<%@ Page Title="View Student" Language="C#" MasterPageFile="~/Department.Master" AutoEventWireup="true" CodeBehind="ViewStudent.aspx.cs" Inherits="Placement_Automation.ViewStudent" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        /* Page specific styles */
        .page-header {
            background: white;
            padding: 20px 25px;
            border-radius: 15px;
            margin-bottom: 25px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 20px;
        }

        .header-title h2 {
            color: #1a2b4c;
            font-size: 1.8em;
            margin-bottom: 5px;
        }

        .header-title p {
            color: #6c757d;
            margin: 0;
        }

        .back-link {
            background: #6c757d;
            color: white;
            padding: 10px 20px;
            border-radius: 8px;
            text-decoration: none;
            transition: all 0.3s ease;
        }

        .back-link:hover {
            background: #5a6268;
            color: white;
            text-decoration: none;
        }

        .student-container {
            background: white;
            border-radius: 15px;
            padding: 30px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }

        /* Profile Header */
        .profile-header {
            background: linear-gradient(135deg, #f5f9ff 0%, #e3f2fd 100%);
            border-radius: 15px;
            padding: 25px;
            margin-bottom: 30px;
            display: flex;
            align-items: center;
            gap: 25px;
            border: 2px solid #e0e7ff;
        }

        .profile-avatar {
            width: 90px;
            height: 90px;
            background: linear-gradient(135deg, #1a2b4c 0%, #0f1a2f 100%);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 2.8em;
            color: white;
            box-shadow: 0 5px 15px rgba(26, 43, 76, 0.3);
        }

        .profile-info h3 {
            color: #1a2b4c;
            font-size: 2em;
            margin-bottom: 5px;
        }

        .profile-info p {
            color: #666;
            font-size: 1.1em;
        }

        .profile-badge {
            display: inline-block;
            background: #28a745;
            color: white;
            padding: 5px 15px;
            border-radius: 30px;
            font-size: 0.85em;
            margin-left: 10px;
            vertical-align: middle;
        }

        /* Info Cards Grid */
        .info-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 25px;
            margin-bottom: 30px;
        }

        .info-card {
            background: white;
            border: 2px solid #e0e7ff;
            border-radius: 15px;
            overflow: hidden;
            transition: all 0.3s ease;
        }

        .info-card:hover {
            border-color: #1a2b4c;
            transform: translateY(-3px);
            box-shadow: 0 10px 25px rgba(0, 0, 0, 0.1);
        }

        .card-header {
            background: linear-gradient(135deg, #f5f9ff 0%, #e3f2fd 100%);
            padding: 15px 20px;
            border-bottom: 2px solid #e0e7ff;
        }

        .card-header h3 {
            color: #1a2b4c;
            font-size: 1.2em;
            display: flex;
            align-items: center;
            gap: 10px;
            margin: 0;
        }

        .card-body {
            padding: 20px;
        }

        .info-row {
            display: flex;
            padding: 12px;
            border-bottom: 1px solid #e0e7ff;
        }

        .info-row:last-child {
            border-bottom: none;
        }

        .info-label {
            font-weight: 600;
            width: 140px;
            color: #1a2b4c;
        }

        .info-value {
            flex: 1;
            color: #333;
        }

        /* Academic Progress */
        .progress-section {
            background: white;
            border: 2px solid #e0e7ff;
            border-radius: 15px;
            padding: 25px;
            margin-bottom: 30px;
        }

        .progress-title {
            color: #1a2b4c;
            font-size: 1.2em;
            margin-bottom: 20px;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .progress-grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 20px;
        }

        .progress-item {
            text-align: center;
            padding: 15px;
            background: #f8f9fa;
            border-radius: 10px;
        }

        .progress-label {
            color: #666;
            font-size: 0.9em;
            margin-bottom: 8px;
        }

        .progress-value {
            font-size: 1.8em;
            font-weight: 700;
            color: #1a2b4c;
        }

        .progress-bar {
            background: #e0e7ff;
            height: 8px;
            border-radius: 10px;
            margin-top: 10px;
            overflow: hidden;
        }

        .progress-bar-fill {
            background: linear-gradient(90deg, #1a2b4c, #4a5b7c);
            height: 100%;
            border-radius: 10px;
            transition: width 0.3s ease;
        }

        /* Resume Section */
        .resume-section {
            background: white;
            border: 2px solid #e0e7ff;
            border-radius: 15px;
            padding: 25px;
            margin-bottom: 30px;
        }

        .resume-link {
            display: inline-flex;
            align-items: center;
            gap: 10px;
            background: #e3f2fd;
            color: #1a2b4c;
            padding: 12px 25px;
            border-radius: 10px;
            text-decoration: none;
            font-weight: 600;
            transition: all 0.3s ease;
        }

        .resume-link:hover {
            background: #bbdefb;
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(26, 43, 76, 0.2);
            color: #1a2b4c;
            text-decoration: none;
        }

        .no-resume {
            background: #f8d7da;
            color: #721c24;
            padding: 12px 25px;
            border-radius: 10px;
            display: inline-block;
        }

        /* Action Buttons */
        .action-buttons {
            display: flex;
            gap: 15px;
            justify-content: center;
            margin-top: 30px;
            flex-wrap: wrap;
        }

        .btn-edit {
            background: linear-gradient(135deg, #1a2b4c 0%, #0f1a2f 100%);
            color: white;
            padding: 15px 40px;
            border: none;
            border-radius: 50px;
            font-size: 1.1em;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            box-shadow: 0 4px 15px rgba(26, 43, 76, 0.3);
            text-decoration: none;
            display: inline-block;
        }

        .btn-edit:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(26, 43, 76, 0.4);
            color: white;
            text-decoration: none;
        }

        .btn-delete {
            background: linear-gradient(135deg, #dc3545 0%, #c82333 100%);
            color: white;
            padding: 15px 40px;
            border: none;
            border-radius: 50px;
            font-size: 1.1em;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            box-shadow: 0 4px 15px rgba(220, 53, 69, 0.3);
            text-decoration: none;
            display: inline-block;
        }

        .btn-delete:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(220, 53, 69, 0.4);
            color: white;
            text-decoration: none;
        }

        /* Message Panel */
        .message-panel {
            padding: 15px 20px;
            border-radius: 12px;
            margin-bottom: 20px;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .message-success {
            background: #d4edda;
            border-left: 6px solid #28a745;
            color: #155724;
        }

        .message-error {
            background: #f8d7da;
            border-left: 6px solid #dc3545;
            color: #721c24;
        }

        /* Dialog styles */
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
            max-width: 450px;
            padding: 30px;
            text-align: center;
            animation: dialogPop 0.3s ease;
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
            font-size: 4em;
            margin-bottom: 20px;
        }

        .dialog-title {
            font-size: 1.8em;
            font-weight: 700;
            color: #1a2b4c;
            margin-bottom: 15px;
        }

        .dialog-message {
            color: #4b5563;
            margin-bottom: 25px;
            line-height: 1.6;
        }

        .dialog-buttons {
            display: flex;
            gap: 15px;
            justify-content: center;
        }

        .dialog-btn {
            padding: 12px 30px;
            border: none;
            border-radius: 8px;
            font-weight: 600;
            cursor: pointer;
            font-size: 1em;
            min-width: 120px;
            color: white;
            transition: all 0.3s ease;
        }

        .dialog-btn-success { 
            background: #28a745;
        }

        .dialog-btn-success:hover {
            background: #218838;
            transform: translateY(-2px);
        }

        .dialog-btn-danger { 
            background: #dc3545;
        }

        .dialog-btn-danger:hover {
            background: #c82333;
            transform: translateY(-2px);
        }

        .dialog-btn-secondary { 
            background: #6c757d;
        }

        .dialog-btn-secondary:hover {
            background: #5a6268;
            transform: translateY(-2px);
        }

        /* Responsive */
        @media screen and (max-width: 768px) {
            .page-header {
                flex-direction: column;
                text-align: center;
            }
            
            .header-title h2 {
                font-size: 1.5em;
            }
            
            .student-container {
                padding: 20px;
            }
            
            .info-grid {
                grid-template-columns: 1fr;
            }
            
            .progress-grid {
                grid-template-columns: 1fr;
            }
            
            .profile-header {
                flex-direction: column;
                text-align: center;
                padding: 20px;
            }
            
            .action-buttons {
                flex-direction: column;
            }
            
            .btn-edit, .btn-delete {
                width: 100%;
                text-align: center;
            }
            
            .info-row {
                flex-direction: column;
                gap: 5px;
            }
            
            .info-label {
                width: 100%;
            }
        }

        @media screen and (max-width: 480px) {
            .dialog-box {
                padding: 20px;
            }
            
            .dialog-buttons {
                flex-direction: column;
            }
            
            .dialog-btn {
                width: 100%;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <!-- Delete Confirmation Dialog -->
    <div id="deleteDialog" class="dialog-overlay" style="display: none;">
        <div class="dialog-box">
            <div class="dialog-icon">⚠️</div>
            <div class="dialog-title">Confirm Delete</div>
            <div class="dialog-message" id="deleteMessage"></div>
            <div class="dialog-buttons">
                <asp:Button ID="btnConfirmDelete" runat="server" Text="Delete" CssClass="dialog-btn dialog-btn-danger" OnClick="btnConfirmDelete_Click" />
                <button type="button" class="dialog-btn dialog-btn-secondary" onclick="hideDeleteDialog()">Cancel</button>
            </div>
        </div>
    </div>

    <!-- Message Dialog -->
    <div id="messageDialog" class="dialog-overlay">
        <div class="dialog-box">
            <div class="dialog-icon" id="msgDialogIcon">✅</div>
            <div class="dialog-title" id="msgDialogTitle"></div>
            <div class="dialog-message" id="msgDialogMessage"></div>
            <div class="dialog-buttons">
                <button type="button" class="dialog-btn dialog-btn-success" id="msgDialogOkBtn" onclick="hideMessageDialog()">OK</button>
            </div>
        </div>
    </div>

    <!-- Page Header -->
    <div class="page-header">
        <div class="header-title">
            <h2>📄 Student Profile</h2>
            <p>View complete student information</p>
        </div>
        <a href="DepartmentDashboard.aspx" class="back-link">← Back to Dashboard</a>
    </div>

    <!-- Main Content -->
    <div class="student-container">
        <!-- Message Panel -->
        <asp:Panel ID="pnlMessage" runat="server" Visible="false" CssClass="message-panel">
            <asp:Label ID="lblMessage" runat="server" />
        </asp:Panel>

        <!-- Profile Header -->
        <div class="profile-header">
            <div class="profile-avatar">
                👤
            </div>
            <div class="profile-info">
                <h3>
                    <asp:Label ID="lblFullName" runat="server" />
                    <asp:Label ID="lblStatusBadge" runat="server" CssClass="profile-badge" Visible="false" Text="Placed" />
                </h3>
                <p>
                    <asp:Label ID="lblRegisterNo" runat="server" /> | 
                    <asp:Label ID="lblDepartment" runat="server" /> | 
                    <asp:Label ID="lblYear" runat="server" />
                </p>
            </div>
        </div>

        <!-- Personal Information Card -->
        <div class="info-grid">
            <div class="info-card">
                <div class="card-header">
                    <h3>👤 Personal Information</h3>
                </div>
                <div class="card-body">
                    <div class="info-row">
                        <span class="info-label">Full Name:</span>
                        <span class="info-value"><asp:Label ID="lblFullNameValue" runat="server" Text="-" /></span>
                    </div>
                    <div class="info-row">
                        <span class="info-label">Register No:</span>
                        <span class="info-value"><asp:Label ID="lblRegisterNoValue" runat="server" Text="-" /></span>
                    </div>
                    <div class="info-row">
                        <span class="info-label">Roll No:</span>
                        <span class="info-value"><asp:Label ID="lblRollNo" runat="server" Text="-" /></span>
                    </div>
                    <div class="info-row">
                        <span class="info-label">Gender:</span>
                        <span class="info-value"><asp:Label ID="lblGender" runat="server" Text="-" /></span>
                    </div>
                    <div class="info-row">
                        <span class="info-label">Aadhar No:</span>
                        <span class="info-value"><asp:Label ID="lblAadhar" runat="server" Text="-" /></span>
                    </div>
                    <div class="info-row">
                        <span class="info-label">Community:</span>
                        <span class="info-value"><asp:Label ID="lblCommunity" runat="server" Text="-" /></span>
                    </div>
                </div>
            </div>

            <!-- Contact Information Card -->
            <div class="info-card">
                <div class="card-header">
                    <h3>📞 Contact Information</h3>
                </div>
                <div class="card-body">
                    <div class="info-row">
                        <span class="info-label">Contact No:</span>
                        <span class="info-value"><asp:Label ID="lblContact" runat="server" Text="-" /></span>
                    </div>
                    <div class="info-row">
                        <span class="info-label">Email:</span>
                        <span class="info-value"><asp:Label ID="lblEmail" runat="server" Text="-" /></span>
                    </div>
                </div>
            </div>
        </div>

        <!-- Academic Information Card -->
        <div class="info-card" style="margin-bottom: 30px;">
            <div class="card-header">
                <h3>🎓 Academic Information</h3>
            </div>
            <div class="card-body">
                <div class="info-row">
                    <span class="info-label">Department:</span>
                    <span class="info-value"><asp:Label ID="lblDepartmentValue" runat="server" Text="-" /></span>
                </div>
                <div class="info-row">
                    <span class="info-label">Course:</span>
                    <span class="info-value"><asp:Label ID="lblCourse" runat="server" Text="-" /></span>
                </div>
                <div class="info-row">
                    <span class="info-label">Year:</span>
                    <span class="info-value"><asp:Label ID="lblYearValue" runat="server" Text="-" /></span>
                </div>
                <div class="info-row">
                    <span class="info-label">Batch:</span>
                    <span class="info-value"><asp:Label ID="lblBatch" runat="server" Text="-" /></span>
                </div>
            </div>
        </div>

        <!-- Academic Progress -->
        <div class="progress-section">
            <h3 class="progress-title">📊 Academic Performance</h3>
            <div class="progress-grid">
                <div class="progress-item">
                    <div class="progress-label">10th Percentage</div>
                    <div class="progress-value"><asp:Label ID="lbl10th" runat="server" Text="-" /></div>
                    <div class="progress-bar">
                        <div class="progress-bar-fill" id="progress10th" runat="server" style="width: 0%"></div>
                    </div>
                </div>
                <div class="progress-item">
                    <div class="progress-label">12th Percentage</div>
                    <div class="progress-value"><asp:Label ID="lbl12th" runat="server" Text="-" /></div>
                    <div class="progress-bar">
                        <div class="progress-bar-fill" id="progress12th" runat="server" style="width: 0%"></div>
                    </div>
                </div>
                <div class="progress-item">
                    <div class="progress-label">CGPA</div>
                    <div class="progress-value"><asp:Label ID="lblCGPA" runat="server" Text="-" /></div>
                    <div class="progress-bar">
                        <div class="progress-bar-fill" id="progressCGPA" runat="server" style="width: 0%"></div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Resume Section -->
        <div class="resume-section">
            <h3 class="progress-title">📎 Resume</h3>
            <asp:HyperLink ID="lnkResume" runat="server" CssClass="resume-link" Target="_blank" Visible="false">
                📄 View Resume
            </asp:HyperLink>
            <asp:Label ID="lblNoResume" runat="server" CssClass="no-resume" Text="No resume uploaded" Visible="false" />
        </div>

        <!-- Action Buttons -->
        <div class="action-buttons">
            <asp:LinkButton ID="btnEdit" runat="server" CssClass="btn-edit" OnClick="btnEdit_Click">
                ✏️ Edit Student
            </asp:LinkButton>
            <asp:LinkButton ID="btnDelete" runat="server" CssClass="btn-delete" OnClientClick="return confirmDelete();">
                🗑️ Delete Student
            </asp:LinkButton>
        </div>

        <asp:HiddenField ID="hfStudentID" runat="server" />
    </div>

    <script type="text/javascript">
        function confirmDelete() {
            var studentName = '<%= lblFullName.Text %>';
            document.getElementById('deleteMessage').innerHTML = 'Are you sure you want to delete <strong>' + studentName + '</strong>\'s record? This action cannot be undone.';
            document.getElementById('deleteDialog').style.display = 'flex';
            return false;
        }

        function hideDeleteDialog() {
            document.getElementById('deleteDialog').style.display = 'none';
        }

        function showSuccessDialog(message) {
            document.getElementById('msgDialogIcon').innerHTML = '✅';
            document.getElementById('msgDialogTitle').innerHTML = 'Success!';
            document.getElementById('msgDialogMessage').innerHTML = message;
            document.getElementById('msgDialogOkBtn').className = 'dialog-btn dialog-btn-success';
            document.getElementById('messageDialog').style.display = 'flex';
        }

        function showErrorDialog(message) {
            document.getElementById('msgDialogIcon').innerHTML = '❌';
            document.getElementById('msgDialogTitle').innerHTML = 'Error!';
            document.getElementById('msgDialogMessage').innerHTML = message;
            document.getElementById('msgDialogOkBtn').className = 'dialog-btn dialog-btn-danger';
            document.getElementById('messageDialog').style.display = 'flex';
        }

        function hideMessageDialog() {
            document.getElementById('messageDialog').style.display = 'none';
            // Redirect to dashboard after successful delete
            window.location.href = 'DepartmentDashboard.aspx';
        }

        window.onclick = function(event) {
            var deleteDialog = document.getElementById('deleteDialog');
            var messageDialog = document.getElementById('messageDialog');
            
            if (event.target == deleteDialog) {
                deleteDialog.style.display = 'none';
            }
            if (event.target == messageDialog) {
                messageDialog.style.display = 'none';
            }
        }
    </script>
</asp:Content>