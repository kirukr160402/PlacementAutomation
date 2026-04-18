<%@ Page Title="Add User - Placement Coordinator" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="AddUser.aspx.cs" Inherits="Placement_Automation.AddUser" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style type="text/css">
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body, form {
            overflow-x: hidden !important;
            max-width: 100% !important;
        }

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

        .form-body {
            padding: 30px 25px;
            background: #ffffff;
            overflow-x: hidden !important;
        }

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
            margin-bottom: 8px;
            font-size: 0.95em;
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
            padding: 12px 16px;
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

        select.form-control {
            appearance: none;
            background-image: url("data:image/svg+xml;charset=UTF-8,%3csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='%231976d2' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'%3e%3cpolyline points='6 9 12 15 18 9'%3e%3c/polyline%3e%3c/svg%3e");
            background-repeat: no-repeat;
            background-position: right 12px center;
            background-size: 14px;
        }

        .password-wrapper {
            position: relative;
            display: flex;
            align-items: center;
        }

        .password-wrapper input {
            flex: 1;
            padding-right: 45px;
        }

        .toggle-password {
            position: absolute;
            right: 12px;
            cursor: pointer;
            font-size: 1.2em;
            background: none;
            border: none;
            padding: 5px;
            color: #1976d2;
        }

        .toggle-password:hover {
            color: #003366;
        }

        .required::after {
            content: " *";
            color: #dc3545;
            font-weight: bold;
        }

        .button-section {
            margin-top: 25px;
            display: flex;
            gap: 15px;
            align-items: center;
            flex-wrap: wrap;
            justify-content: flex-end;
        }

        .btn {
            padding: 12px 30px;
            border: none;
            border-radius: 50px;
            font-size: 0.95em;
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
            background: linear-gradient(135deg, #002244 0%, #1565c0 100%);
            transform: translateY(-2px);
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

        .btn-danger {
            background: white;
            color: #dc3545;
            border: 2px solid #dc3545;
            padding: 6px 12px;
            border-radius: 8px;
            font-size: 0.85em;
            cursor: pointer;
        }

        .btn-danger:hover {
            background: #dc3545;
            color: white;
        }

        .btn-warning {
            background: white;
            color: #ffc107;
            border: 2px solid #ffc107;
            padding: 6px 12px;
            border-radius: 8px;
            font-size: 0.85em;
            margin-right: 5px;
            cursor: pointer;
            text-decoration: none;
            display: inline-block;
        }

        .btn-warning:hover {
            background: #ffc107;
            color: white;
            text-decoration: none;
        }

        .user-list-section {
            margin-top: 40px;
            padding-top: 20px;
            border-top: 2px solid #e0e7ff;
        }

        .user-list-section h3 {
            color: #1e3c72;
            margin-bottom: 15px;
            font-size: 1.2em;
            display: flex;
            align-items: center;
            gap: 10px;
            flex-wrap: wrap;
        }

        .table-container {
            overflow-x: auto;
            border-radius: 12px;
            border: 2px solid #e0e7ff;
        }

        .user-table {
            width: 100%;
            border-collapse: collapse;
            min-width: 700px;
        }

        .user-table th {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
            padding: 12px 8px;
            font-weight: 600;
            text-align: left;
            font-size: 0.85rem;
            white-space: nowrap;
        }

        .user-table td {
            padding: 10px 8px;
            border-bottom: 1px solid #e0e7ff;
            font-size: 0.85rem;
            word-wrap: break-word;
            max-width: 200px;
        }

        .user-table tr:hover {
            background: #f5f9ff;
        }

        .grid-pager {
            padding: 15px;
            text-align: center;
            background: #f5f9ff;
            border-top: 1px solid #e0e7ff;
        }

        .action-buttons {
            display: flex;
            gap: 6px;
            flex-wrap: wrap;
        }

        .hint {
            font-size: 0.75em;
            color: #6c757d;
            margin-top: 5px;
        }

        .password-cell {
            font-family: monospace;
            font-size: 0.85em;
            word-break: break-all;
        }
        
        .dialog-overlay {
            display: none;
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(0,0,0,0.5);
            z-index: 9999;
            justify-content: center;
            align-items: center;
        }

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
            .button-section {
                flex-direction: column;
            }
            .btn {
                width: 100%;
            }
            .action-buttons {
                flex-direction: column;
            }
            .user-table th, .user-table td {
                padding: 8px 6px;
                font-size: 0.75rem;
            }
            .user-table {
                min-width: 600px;
            }
        }

        @media screen and (max-width: 480px) {
            .user-table {
                min-width: 500px;
            }
            .user-table th, .user-table td {
                padding: 6px 4px;
                font-size: 0.7rem;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="container">
        <div class="header">
            <h2>👥 User Management</h2>
            <p>Add and manage Placement Coordinators and Department Coordinators</p>
        </div>

        <div class="form-body">
            <asp:Panel ID="pnlMessage" runat="server" Visible="false" CssClass="msg">
                <asp:Label ID="lblMessage" runat="server" />
            </asp:Panel>

            <asp:HiddenField ID="hfUserID" runat="server" Value="0" />
            <asp:HiddenField ID="hfEditMode" runat="server" Value="false" />
            <asp:HiddenField ID="hfDeleteUserId" runat="server" Value="0" />

            <div class="form-grid">
                <div class="form-group">
                    <label><i>👤</i> <span class="required">Full Name</span></label>
                    <asp:TextBox ID="txtFullName" runat="server" CssClass="form-control" placeholder="Enter full name" />
                </div>

                <div class="form-group">
                    <label><i>🔑</i> <span class="required">Username</span></label>
                    <asp:TextBox ID="txtUsername" runat="server" CssClass="form-control" placeholder="Enter username" />
                    <span class="hint">Username must be unique</span>
                </div>

                <div class="form-group">
    <label><i>🔒</i> <span class="required">Password</span></label>
    <div class="password-wrapper">
        <asp:TextBox ID="txtPassword" runat="server" CssClass="form-control" TextMode="Password" placeholder="Enter password" />
        <button type="button" class="toggle-password" onclick="togglePasswordVisibility()">👁️</button>
    </div>
    <span class="hint" id="passwordHint">Click the eye icon to show/hide password.</span>
</div>

                <div class="form-group">
                    <label><i>📧</i> <span class="required">Email</span></label>
                    <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" placeholder="Enter email address" />
                </div>

                <div class="form-group">
                    <label><i>👔</i> <span class="required">User Role</span></label>
                    <asp:DropDownList ID="ddlUserRole" runat="server" CssClass="form-control" AutoPostBack="true" OnSelectedIndexChanged="ddlUserRole_SelectedIndexChanged">
                        <asp:ListItem Text="-- Select Role --" Value="" />
                        <asp:ListItem Text="Placement Coordinator" Value="1" />
                        <asp:ListItem Text="Department Coordinator" Value="2" />
                    </asp:DropDownList>
                </div>

                <div class="form-group" id="divDepartment" runat="server" visible="false">
                    <label><i>🏛️</i> <span class="required">Department</span></label>
                    <asp:DropDownList ID="ddlDepartment" runat="server" CssClass="form-control">
                        <asp:ListItem Text="-- Select Department --" Value="" />
                        <asp:ListItem Text="Computer Science" Value="Computer Science" />
                        <asp:ListItem Text="Biochemistry" Value="Biochemistry" />
                        <asp:ListItem Text="Microbiology" Value="Microbiology" />
                        <asp:ListItem Text="English" Value="English" />
                        <asp:ListItem Text="Commerce(PA)" Value="Commerce(PA)" />
                    </asp:DropDownList>
                    <span class="hint">Select department for Department Coordinator</span>
                </div>
            </div>

            <div class="button-section">
                <asp:Button ID="btnSave" runat="server" Text="Add User" CssClass="btn btn-primary" OnClick="btnSave_Click" />
                <asp:Button ID="btnUpdate" runat="server" Text="Update User" CssClass="btn btn-primary" OnClick="btnUpdate_Click" Visible="false" />
                <asp:Button ID="btnCancelEdit" runat="server" Text="Cancel Edit" CssClass="btn btn-secondary" OnClick="btnCancelEdit_Click" Visible="false" />
                <asp:Button ID="btnReset" runat="server" Text="Reset Form" CssClass="btn btn-secondary" OnClick="btnReset_Click" OnClientClick="return confirmReset();" CausesValidation="false" />
            </div>

            <!-- User List Section -->
            <div class="user-list-section">
                <h3><i>📋</i> User List</h3>
                <div class="table-container">
                    <asp:GridView ID="gvUsers" runat="server" CssClass="user-table" AutoGenerateColumns="False" 
                        DataKeyNames="UserID" AllowPaging="True" PageSize="10" 
                        OnPageIndexChanging="gvUsers_PageIndexChanging"
                        OnRowCommand="gvUsers_RowCommand"
                        EmptyDataText="No users found.">
                        <Columns>
                            <asp:BoundField DataField="UserID" HeaderText="ID" Visible="false" />
                            <asp:BoundField DataField="FullName" HeaderText="Full Name" />
                            <asp:BoundField DataField="Username" HeaderText="Username" />
                            <asp:BoundField DataField="Password" HeaderText="Password" ItemStyle-CssClass="password-cell" />
                            <asp:BoundField DataField="Email" HeaderText="Email" />
                            <asp:BoundField DataField="RoleName" HeaderText="Role" />
                            <asp:BoundField DataField="Department" HeaderText="Department" />
                            <asp:TemplateField HeaderText="Actions">
                                <ItemTemplate>
                                    <div class="action-buttons">
                                        <asp:Button ID="btnEdit" runat="server" Text="✏️ Edit" 
                                            CommandName="EditUser" CommandArgument='<%# Eval("UserID") %>' 
                                            CssClass="btn-warning" CausesValidation="false" />
                                        <asp:Button ID="btnDelete" runat="server" Text="🗑️ Delete" 
                                            CommandName="DeleteUser" CommandArgument='<%# Eval("UserID") %>'
                                            CssClass="btn-danger" CausesValidation="false" />
                                    </div>
                                </ItemTemplate>
                            </asp:TemplateField>
                        </Columns>
                        <PagerStyle CssClass="grid-pager" />
                    </asp:GridView>
                </div>
            </div>
        </div>
    </div>

    <!-- Delete Confirmation Dialog -->
    <div id="deleteDialog" class="dialog-overlay" style="display: none;">
        <div style="background: white; border-radius: 15px; width: 90%; max-width: 380px; padding: 25px; text-align: center;">
            <div style="font-size: 3em; margin-bottom: 15px;">⚠️</div>
            <div style="font-size: 1.3em; font-weight: 700; color: #1e3c72; margin-bottom: 10px;">Confirm Delete</div>
            <div id="deleteMessage" style="color: #666; margin-bottom: 20px;"></div>
            <div style="display: flex; gap: 10px; justify-content: center;">
                <button type="button" class="btn-danger" style="padding: 10px 25px; border-radius: 8px;" onclick="confirmDeleteAction()">Delete</button>
                <button type="button" class="btn-secondary" style="padding: 10px 25px; border-radius: 8px;" onclick="hideDeleteDialog()">Cancel</button>
            </div>
        </div>
    </div>

    <script type="text/javascript">
        // Toggle password visibility for the form input
        function togglePasswordVisibility() {
            var txtPassword = document.getElementById('<%= txtPassword.ClientID %>');
            if (txtPassword.type === "password") {
                txtPassword.type = "text";
            } else {
                txtPassword.type = "password";
            }
        }
        
        // Add this function to your existing JavaScript
function updatePasswordHint(isEditMode) {
    var hintSpan = document.getElementById('passwordHint');
    if (hintSpan) {
        if (isEditMode) {
            hintSpan.innerHTML = 'Leave password blank to keep current password. Click the eye icon to show/hide password.';
        } else {
            hintSpan.innerHTML = 'Click the eye icon to show/hide password.';
        }
    }
}

        function showDeleteConfirm(userId, userName) {
            document.getElementById('deleteMessage').innerHTML = 'Are you sure you want to delete <strong>' + userName + '</strong>? This action cannot be undone.';
            document.getElementById('<%= hfDeleteUserId.ClientID %>').value = userId;
            document.getElementById('deleteDialog').style.display = 'flex';
        }

        function confirmDeleteAction() {
            var userId = document.getElementById('<%= hfDeleteUserId.ClientID %>').value;
            if (userId && userId != '0') {
                __doPostBack('DeleteUser', userId);
            }
            hideDeleteDialog();
        }

        function hideDeleteDialog() {
            document.getElementById('deleteDialog').style.display = 'none';
            document.getElementById('<%= hfDeleteUserId.ClientID %>').value = '0';
        }

        function confirmReset() {
            return confirm('Are you sure you want to reset the form? All entered data will be lost.');
        }
    </script>
</asp:Content>