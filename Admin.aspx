<%@ Page Title="Admin Panel - Student Management" Language="C#" MasterPageFile="~/Department.Master" AutoEventWireup="true" CodeBehind="Admin.aspx.cs" Inherits="Placement_Automation.Admin" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style type="text/css">
        /* ===== GLOBAL RESET - PREVENT HORIZONTAL SCROLL ===== */
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body, form {
            overflow-x: hidden !important;
            max-width: 100% !important;
        }

        /* ===== MAIN CONTAINER - FULL WIDTH WITHOUT OVERFLOW ===== */
        .container {
            width: 100%;
            max-width: 100%;
            margin: 0 auto;
            background: white;
            border-radius: 20px;
            box-shadow: 0 20px 60px rgba(0, 0, 0, 0.3);
            overflow: hidden;
            overflow-x: hidden !important;
        }

        /* ===== HEADER ===== */
        .header {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
            padding: 30px 25px;
            text-align: center;
        }

        .header h2 {
            font-size: 2em;
            margin-bottom: 10px;
            font-weight: 600;
            word-wrap: break-word;
        }

        .header p {
            font-size: 1em;
            opacity: 0.9;
            word-wrap: break-word;
        }

        /* ===== FORM BODY ===== */
        .form-body {
            padding: 30px 25px;
            background: #ffffff;
            overflow-x: hidden;
        }

        /* ===== MESSAGE STYLES ===== */
        .msg {
            padding: 15px 20px;
            border-radius: 12px;
            margin-bottom: 25px;
            display: flex;
            align-items: center;
            animation: slideDown 0.5s ease;
            font-weight: 500;
            word-wrap: break-word;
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
            from { opacity: 0; transform: translateY(-20px); }
            to { opacity: 1; transform: translateY(0); }
        }

        /* ===== SECTION HEADERS ===== */
        .section-header {
            margin: 15px 0 20px 0;
            padding-bottom: 10px;
            border-bottom: 2px solid #e0e7ff;
            color: #1e3c72;
            font-size: 1.3em;
            font-weight: 600;
            display: flex;
            align-items: center;
            flex-wrap: wrap;
        }

        .section-header i {
            background: #1976d2;
            color: white;
            width: 32px;
            height: 32px;
            border-radius: 8px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            margin-right: 12px;
            font-style: normal;
        }

        /* ===== SEARCH SECTION ===== */
        .search-section {
            background: #f5f9ff;
            padding: 25px;
            border-radius: 15px;
            border: 2px solid #e0e7ff;
            margin-bottom: 25px;
        }

        .form-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
            gap: 20px;
        }

        .form-group {
            display: flex;
            flex-direction: column;
        }

        .form-group label {
            font-weight: 600;
            color: #1e3c72;
            margin-bottom: 6px;
            font-size: 0.9em;
            display: flex;
            align-items: center;
            flex-wrap: wrap;
        }

        .form-group label i {
            color: #1976d2;
            margin-right: 6px;
            font-style: normal;
        }

        .form-control {
            padding: 10px 14px;
            border: 2px solid #e0e7ff;
            border-radius: 12px;
            font-size: 0.95em;
            transition: all 0.3s ease;
            background: white;
            width: 100%;
            outline: none;
            box-sizing: border-box;
        }

        .form-control:focus {
            border-color: #1976d2;
            box-shadow: 0 0 0 3px rgba(25, 118, 210, 0.1);
        }

        .form-control:hover {
            border-color: #003366;
        }

        select.form-control {
            appearance: none;
            background-image: url("data:image/svg+xml;charset=UTF-8,%3csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='%231976d2' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'%3e%3cpolyline points='6 9 12 15 18 9'%3e%3c/polyline%3e%3c/svg%3e");
            background-repeat: no-repeat;
            background-position: right 12px center;
            background-size: 14px;
        }

        .btn-search-container {
            display: flex;
            gap: 10px;
            align-items: flex-end;
        }

        /* ===== BUTTON STYLES ===== */
        .btn {
            padding: 10px 24px;
            border: none;
            border-radius: 50px;
            font-size: 0.95em;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            min-width: 130px;
        }

        .btn-primary {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
        }

        .btn-primary:hover {
            background: linear-gradient(135deg, #002244 0%, #1565c0 100%);
            transform: translateY(-2px);
        }

        .btn-secondary {
            background: white;
            color: #1976d2;
            border: 2px solid #1976d2;
            padding: 10px 24px;
            border-radius: 50px;
            font-size: 0.95em;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            min-width: 130px;
        }

        .btn-secondary:hover {
            background: #e3f2fd;
            transform: translateY(-2px);
        }

        .btn-success {
            background: linear-gradient(135deg, #28a745 0%, #34ce57 100%);
            color: white;
        }

        .btn-success:hover {
            background: linear-gradient(135deg, #218838 0%, #28a745 100%);
            transform: translateY(-2px);
        }

        .btn-add-new {
            background: rgba(255, 255, 255, 0.2);
            color: white;
            padding: 10px 20px;
            border-radius: 8px;
            text-decoration: none;
            font-weight: 600;
            transition: all 0.3s ease;
            display: inline-block;
            border: 1px solid rgba(255, 255, 255, 0.3);
            font-size: 0.85rem;
        }

        .btn-add-new:hover {
            background: rgba(255, 255, 255, 0.3);
            transform: translateY(-2px);
            color: white;
            text-decoration: none;
        }

        .btn-edit {
            background: #1976d2;
            color: white;
            padding: 5px 12px;
            border-radius: 8px;
            font-weight: 500;
            cursor: pointer;
            border: none;
            font-size: 0.75rem;
            text-decoration: none;
            display: inline-block;
            transition: all 0.2s ease;
        }

        .btn-edit:hover {
            background: #1565c0;
            transform: translateY(-1px);
            color: white;
            text-decoration: none;
        }

        .btn-delete {
            background: #dc3545;
            color: white;
            padding: 5px 12px;
            border-radius: 8px;
            font-weight: 500;
            cursor: pointer;
            border: none;
            font-size: 0.75rem;
            text-decoration: none;
            display: inline-block;
            transition: all 0.2s ease;
        }

        .btn-delete:hover {
            background: #c82333;
            transform: translateY(-1px);
            color: white;
            text-decoration: none;
        }

        .btn-view {
            background: #28a745;
            color: white;
            padding: 5px 12px;
            border-radius: 8px;
            font-weight: 500;
            cursor: pointer;
            border: none;
            font-size: 0.75rem;
            text-decoration: none;
            display: inline-block;
            transition: all 0.2s ease;
        }

        .btn-view:hover {
            background: #218838;
            transform: translateY(-1px);
            color: white;
            text-decoration: none;
        }

        /* ===== TABLE STYLES ===== */
        .table-container {
            background: white;
            border-radius: 15px;
            border: 2px solid #e0e7ff;
            overflow-x: auto;
            margin-top: 20px;
        }

        .student-table {
            width: 100%;
            border-collapse: collapse;
            min-width: 800px;
        }

        .student-table th {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
            padding: 12px 10px;
            font-weight: 600;
            text-align: left;
            font-size: 0.85rem;
        }

        .student-table td {
            padding: 10px;
            border-bottom: 1px solid #e0e7ff;
            color: #334155;
        }

        .student-table tr:hover {
            background: #f5f9ff;
        }

        .action-buttons {
            display: flex;
            gap: 6px;
            flex-wrap: wrap;
        }

        /* ===== ACTIVE FILTERS ===== */
        .active-filters {
            background: #f5f9ff;
            padding: 12px 16px;
            border-radius: 12px;
            margin-bottom: 20px;
            display: flex;
            flex-wrap: wrap;
            gap: 8px;
            align-items: center;
            border-left: 4px solid #1976d2;
        }

        .active-filters span:first-child {
            font-weight: 600;
            color: #1e3c72;
            font-size: 0.85rem;
        }

        .active-filter-item {
            background: white;
            color: #1976d2;
            padding: 4px 12px;
            border-radius: 20px;
            font-size: 0.75rem;
            border: 1px solid #e0e7ff;
        }

        /* ===== PAGER STYLES ===== */
        .grid-pager {
            padding: 15px;
            text-align: center;
            background: #f5f9ff;
            border-top: 1px solid #e0e7ff;
        }

        .grid-pager a, .grid-pager span {
            padding: 6px 12px;
            margin: 0 2px;
            border-radius: 8px;
            text-decoration: none;
            display: inline-block;
            transition: all 0.2s ease;
            font-size: 0.8rem;
        }

        .grid-pager a {
            background: white;
            color: #1976d2;
            border: 1px solid #e0e7ff;
        }

        .grid-pager a:hover {
            background: #1976d2;
            color: white;
            border-color: #1976d2;
        }

        .grid-pager span {
            background: #1976d2;
            color: white;
            border: 1px solid #1976d2;
        }

        /* ===== DIALOG STYLES ===== */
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
            max-width: 380px;
            padding: 24px;
            text-align: center;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.2);
        }

        .dialog-icon {
            font-size: 3rem;
            margin-bottom: 12px;
        }

        .dialog-title {
            font-size: 1.3rem;
            font-weight: 700;
            color: #1e3c72;
            margin-bottom: 8px;
        }

        .dialog-message {
            color: #64748b;
            margin-bottom: 20px;
            line-height: 1.5;
            font-size: 0.9rem;
        }

        .dialog-buttons {
            display: flex;
            gap: 10px;
            justify-content: center;
        }

        .dialog-btn {
            padding: 10px 24px;
            border: none;
            border-radius: 8px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.2s ease;
            min-width: 100px;
        }

        .dialog-btn-danger {
            background: #dc3545;
            color: white;
        }

        .dialog-btn-danger:hover {
            background: #c82333;
        }

        .dialog-btn-secondary {
            background: #6c757d;
            color: white;
        }

        .dialog-btn-secondary:hover {
            background: #5a6268;
        }

        .dialog-btn-success {
            background: #28a745;
            color: white;
        }

        .dialog-btn-success:hover {
            background: #218838;
        }

        /* ===== RESPONSIVE ===== */
        @media screen and (max-width: 768px) {
            .form-body {
                padding: 20px 15px;
            }
            .header {
                padding: 20px 15px;
            }
            .header h2 {
                font-size: 1.5em;
            }
            .form-grid {
                grid-template-columns: 1fr;
                gap: 15px;
            }
            .btn-search-container {
                flex-direction: column;
            }
            .btn-search-container .btn {
                width: 100%;
            }
            .action-buttons {
                flex-direction: column;
            }
            .btn-edit, .btn-delete, .btn-view {
                width: 100%;
                text-align: center;
            }
            .dialog-buttons {
                flex-direction: column;
            }
            .dialog-btn {
                width: 100%;
            }
        }

        @media screen and (min-width: 769px) and (max-width: 1024px) {
            .form-grid {
                grid-template-columns: repeat(2, 1fr);
            }
        }

        @media screen and (min-width: 1025px) {
            .form-grid {
                grid-template-columns: repeat(4, 1fr);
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

    <div class="container">
        <div class="header">
    <h2>👨‍💼 Student Management</h2>
    <p>View, edit, and manage all student records</p>
    <div style="margin-top: 15px;">
        <asp:Label ID="lblUserInfo" runat="server" ForeColor="White" Font-Size="0.9em" />
        <a href="AddStudent.aspx" class="btn-add-new" style="margin-left: 15px;">+ Add New Student</a>
    </div>
</div>

        <div class="form-body">
            <!-- Message Panel -->
            <asp:Panel ID="pnlMessage" runat="server" Visible="false" CssClass="msg">
                <asp:Label ID="lblMessage" runat="server" />
            </asp:Panel>

            <!-- Search Section -->
            <div class="search-section">
                <div class="section-header" style="margin-top: 0;">
                    <i>🔍</i> Search & Filter
                </div>
                
                <div class="form-grid">
                    <div class="form-group">
                        <label><i>🔎</i> Search</label>
                        <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control" 
                            placeholder="Name, Roll No, Register No..."></asp:TextBox>
                    </div>
                    
                    <div class="form-group">
                        <label><i>👤</i> Gender</label>
                        <asp:DropDownList ID="ddlFilterGender" runat="server" CssClass="form-control">
                            <asp:ListItem Text="All Genders" Value=""></asp:ListItem>
                            <asp:ListItem Text="Male" Value="Male"></asp:ListItem>
                            <asp:ListItem Text="Female" Value="Female"></asp:ListItem>
                        </asp:DropDownList>
                    </div>
                    
                    <div class="form-group">
                        <label><i>🏛️</i> Department</label>
                        <asp:DropDownList ID="ddlFilterDepartment" runat="server" CssClass="form-control">
                            <asp:ListItem Text="All Departments" Value=""></asp:ListItem>
                            <asp:ListItem Text="Computer Science" Value="Computer Science"></asp:ListItem>
                            <asp:ListItem Text="Biochemistry" Value="Biochemistry"></asp:ListItem>
                            <asp:ListItem Text="Microbiology" Value="Microbiology"></asp:ListItem>
                            <asp:ListItem Text="English" Value="English"></asp:ListItem>
                            <asp:ListItem Text="Commerce(PA)" Value="Commerce(PA)"></asp:ListItem>
                        </asp:DropDownList>
                    </div>

                    <div class="form-group">
                        <label><i>📅</i> Year</label>
                        <asp:DropDownList ID="ddlFilterYear" runat="server" CssClass="form-control">
                            <asp:ListItem Text="All Years" Value=""></asp:ListItem>
                            <asp:ListItem Text="1st Year" Value="1"></asp:ListItem>
                            <asp:ListItem Text="2nd Year" Value="2"></asp:ListItem>
                            <asp:ListItem Text="3rd Year" Value="3"></asp:ListItem>
                        </asp:DropDownList>
                    </div>
                </div>

                <div class="btn-search-container" style="margin-top: 20px;">
                    <asp:Button ID="btnSearch" runat="server" Text="Apply Filters" CssClass="btn btn-primary" OnClick="btnSearch_Click" />
                    <asp:Button ID="btnResetFilters" runat="server" Text="Reset Filters" CssClass="btn btn-secondary" OnClick="btnResetFilters_Click" CausesValidation="false" />
                </div>
            </div>

            <!-- Active Filters Display -->
            <asp:Panel ID="pnlActiveFilters" runat="server" CssClass="active-filters" Visible="false">
                <span>Active Filters:</span>
                <asp:Label ID="lblActiveFilters" runat="server" />
            </asp:Panel>

            <!-- Student List Section -->
            <div class="section-header">
                <i>📋</i> Student List
            </div>

            <div class="table-container">
                <asp:GridView ID="gvStudents" runat="server" CssClass="student-table" AutoGenerateColumns="False" 
                    DataKeyNames="StudentID" AllowPaging="True" PageSize="10" 
                    OnPageIndexChanging="gvStudents_PageIndexChanging"
                    OnRowCommand="gvStudents_RowCommand"
                    EmptyDataText="No students found.">
                    <Columns>
                        <asp:BoundField DataField="StudentID" HeaderText="ID" Visible="false" />
                        <asp:BoundField DataField="Roll_No" HeaderText="Roll No" />
                        <asp:BoundField DataField="FullName" HeaderText="Student Name" />
                        <asp:BoundField DataField="Gender" HeaderText="Gender" />
                        <asp:BoundField DataField="Department" HeaderText="Department" />
                        <asp:BoundField DataField="Year" HeaderText="Year" />
                        <asp:BoundField DataField="CGPA" HeaderText="CGPA" DataFormatString="{0:F2}" />
                        <asp:BoundField DataField="Email" HeaderText="Email" />
                        <asp:TemplateField HeaderText="Actions">
                            <ItemTemplate>
                                <div class="action-buttons">
                                    <asp:LinkButton ID="btnEdit" runat="server" CommandName="EditRecord" 
                                        CommandArgument='<%# Eval("StudentID") %>' CssClass="btn-edit">
                                        ✏️ Edit
                                    </asp:LinkButton>
                                    <asp:LinkButton ID="btnDelete" runat="server" CommandName="DeleteRecord" 
                                        CommandArgument='<%# Eval("StudentID") %>' CssClass="btn-delete"
                                        OnClientClick='<%# "return confirmDelete(\"" + Eval("FullName") + "\", " + Eval("StudentID") + ");" %>'>
                                        🗑️ Delete
                                    </asp:LinkButton>
                                    <asp:LinkButton ID="btnView" runat="server" CommandName="ViewRecord" 
                                        CommandArgument='<%# Eval("StudentID") %>' CssClass="btn-view">
                                        👁️ View
                                    </asp:LinkButton>
                                </div>
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                    <PagerStyle CssClass="grid-pager" />
                    <PagerSettings Mode="NumericFirstLast" FirstPageText="First" LastPageText="Last" />
                </asp:GridView>
            </div>

            <asp:HiddenField ID="hfSelectedStudentID" runat="server" />
        </div>
    </div>

    <script type="text/javascript">
        function confirmDelete(studentName, studentId) {
            document.getElementById('deleteMessage').innerHTML = 'Are you sure you want to delete <strong>' + studentName + '</strong>\'s record? This action cannot be undone.';
            document.getElementById('<%= hfSelectedStudentID.ClientID %>').value = studentId;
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
            window.location.href = 'Admin.aspx';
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