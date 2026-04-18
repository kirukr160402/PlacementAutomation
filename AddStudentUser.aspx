<%@ Page Title="Add Student User" Language="C#" MasterPageFile="~/Department.Master" AutoEventWireup="true" CodeBehind="AddStudentUser.aspx.cs" Inherits="Placement_Automation.AddStudentUser" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style type="text/css">
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        .container {
            width: 100%;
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
            padding: 30px 25px;
            text-align: center;
        }

        .header h2 {
            font-size: 2em;
            margin-bottom: 10px;
            font-weight: 600;
        }

        .header p {
            font-size: 1em;
            opacity: 0.9;
        }

        .form-body {
            padding: 30px 25px;
            background: #ffffff;
        }

        .msg {
            padding: 15px 20px;
            border-radius: 12px;
            margin-bottom: 25px;
            display: flex;
            align-items: center;
            animation: slideDown 0.5s ease;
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
            from { opacity: 0; transform: translateY(-20px); }
            to { opacity: 1; transform: translateY(0); }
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

        .form-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
            gap: 25px;
            margin-bottom: 25px;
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
        }

        .btn-warning:hover {
            background: #ffc107;
            color: white;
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
        }

        .table-container {
            overflow-x: auto;
            border-radius: 12px;
            border: 2px solid #e0e7ff;
        }

        .user-table {
            width: 100%;
            border-collapse: collapse;
            min-width: 800px;
        }

        .user-table th {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
            padding: 12px;
            font-weight: 600;
            text-align: left;
        }

        .user-table td {
            padding: 10px;
            border-bottom: 1px solid #e0e7ff;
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
            gap: 8px;
        }

        .hint {
            font-size: 0.75em;
            color: #6c757d;
            margin-top: 5px;
        }

        .password-cell {
            font-family: monospace;
            font-size: 0.85em;
        }

        @media screen and (max-width: 768px) {
            .form-body {
                padding: 20px 15px;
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
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="container">
        <div class="header">
            <h2>👨‍🎓 Student User Management</h2>
            <p>Add and manage student users for your department</p>
        </div>

        <div class="form-body">

            <asp:Panel ID="pnlMessage" runat="server" Visible="false" CssClass="msg">
                <asp:Label ID="lblMessage" runat="server" />
            </asp:Panel>

            <asp:HiddenField ID="hfUserID" runat="server" Value="0" />
            <asp:HiddenField ID="hfEditMode" runat="server" Value="false" />
            <asp:HiddenField ID="hfDepartment" runat="server" />

            <div class="form-grid">
                <div class="form-group">
                    <label><i>👤</i> <span class="required">Full Name</span></label>
                    <asp:TextBox ID="txtFullName" runat="server" CssClass="form-control" placeholder="Enter full name" />
                    <asp:RequiredFieldValidator ID="rfvFullName" runat="server" 
                        ControlToValidate="txtFullName" ValidationGroup="AddStudUser" ErrorMessage="Full Name is required"
                        Display="None" SetFocusOnError="true"></asp:RequiredFieldValidator>
                    <asp:RegularExpressionValidator ID="revFullName" runat="server" 
                        ControlToValidate="txtFullName" ErrorMessage="Full Name can only contain letters and spaces"
                        ValidationExpression="^[a-zA-Z\s]+$" Display="None"></asp:RegularExpressionValidator>
                </div>

                <div class="form-group">
                    <label><i>🔑</i> <span class="required">Username</span></label>
                    <asp:TextBox ID="txtUsername" runat="server" CssClass="form-control" placeholder="Enter username" />
                    <asp:RequiredFieldValidator ID="rfvUsername" runat="server" 
                        ControlToValidate="txtUsername" ErrorMessage="Username is required" ValidationGroup="AddStudUser"
                        Display="None" SetFocusOnError="true"></asp:RequiredFieldValidator>
                    <asp:RegularExpressionValidator ID="revUsername" runat="server" 
                        ControlToValidate="txtUsername" ErrorMessage="Username must be 3-20 characters (letters, numbers, underscore only)"
                        ValidationExpression="^[a-zA-Z0-9_]{3,20}$" ValidationGroup="AddStudUser" Display="None"></asp:RegularExpressionValidator>
                    <span class="hint">Username must be Student's Roll Number</span>
                </div>

                <div class="form-group">
                    <label><i>🔒</i> <span class="required">Password</span></label>
                    <div class="password-wrapper">
                        <asp:TextBox ID="txtPassword" runat="server" CssClass="form-control" TextMode="Password" placeholder="Enter password" />
                        <button type="button" class="toggle-password" onclick="togglePasswordVisibility()">👁️</button>
                    </div>
                    <asp:RequiredFieldValidator ID="rfvPassword" runat="server" 
                        ControlToValidate="txtPassword" ErrorMessage="Password is required" ValidationGroup="AddStudUser"
                        Display="None" SetFocusOnError="true"></asp:RequiredFieldValidator>
                    <asp:RegularExpressionValidator ID="revPassword" runat="server" 
                        ControlToValidate="txtPassword" ErrorMessage="Password must be at least 6 characters long"
                        ValidationExpression="^.{6,}$" ValidationGroup="AddStudUser" Display="None"></asp:RegularExpressionValidator>
                    <span class="hint">Click the eye icon to show/hide password. Minimum 6 characters.</span>
                </div>

                <div class="form-group">
                    <label><i>📧</i> <span class="required">Email</span></label>
                    <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" placeholder="Enter email address" />
                    <asp:RequiredFieldValidator ID="rfvEmail" runat="server" ValidationGroup="AddStudUser"
                        ControlToValidate="txtEmail" ErrorMessage="Email is required"
                        Display="None" SetFocusOnError="true"></asp:RequiredFieldValidator>
                    <asp:RegularExpressionValidator ID="revEmail" runat="server" 
                        ControlToValidate="txtEmail" ErrorMessage="Please enter a valid email address"
                        ValidationExpression="\w+([-+.']\w+)*@\w+([-.]\w+)*\.\w+([-.]\w+)*" ValidationGroup="AddStudUser"
                        Display="None"></asp:RegularExpressionValidator>
                </div>

                <div class="form-group">
                    <label><i>🏛️</i> <span class="required">Department</span></label>
                    <asp:DropDownList ID="ddlDepartment" runat="server" CssClass="form-control" Enabled="false">
                        <asp:ListItem Text="-- Select Department --" Value="" />
                    </asp:DropDownList>
                    <asp:RequiredFieldValidator ID="rfvDepartment" runat="server" 
                        ControlToValidate="ddlDepartment" ErrorMessage="Department is required"
                        Display="None" ValidationGroup="AddStudUser" SetFocusOnError="true" InitialValue=""></asp:RequiredFieldValidator>
                    <asp:HiddenField ID="hfDepartmentValue" runat="server" />
                    <span class="hint">Students will be added to your department</span>
                </div>
            </div>

            <div class="button-section">
                <asp:Button ID="btnSave" runat="server" Text="Add Student" CssClass="btn btn-primary" ValidationGroup="AddStudUser" OnClick="btnSave_Click" />
                <asp:Button ID="btnUpdate" runat="server" Text="Update Student" CssClass="btn btn-primary" OnClick="btnUpdate_Click" Visible="false" />
                <asp:Button ID="btnCancelEdit" runat="server" Text="Cancel Edit" CssClass="btn btn-secondary" OnClick="btnCancelEdit_Click" Visible="false" />
                <asp:Button ID="btnReset" runat="server" Text="Reset Form" CssClass="btn btn-secondary" OnClick="btnReset_Click" OnClientClick="return confirmReset();" CausesValidation="false" />
            </div>

            <!-- Student List Section -->
            <div class="user-list-section">
                <h3><i>📋</i>User List</h3>
                <div class="table-container">
                    <asp:GridView ID="gvStudents" runat="server" CssClass="user-table" AutoGenerateColumns="False" 
                        DataKeyNames="UserID" AllowPaging="True" PageSize="10" 
                        OnPageIndexChanging="gvStudents_PageIndexChanging"
                        OnRowCommand="gvStudents_RowCommand"
                        EmptyDataText="No students found in your department. Click 'Add Student' to add new students.">
                        <Columns>
                            <asp:BoundField DataField="UserID" HeaderText="ID" Visible="false" />
                            <asp:BoundField DataField="FullName" HeaderText="Full Name" />
                            <asp:BoundField DataField="Username" HeaderText="Username" />
                            <asp:BoundField DataField="Password" HeaderText="Password" ItemStyle-CssClass="password-cell" />
                            <asp:BoundField DataField="Email" HeaderText="Email" />
                            <asp:BoundField DataField="Department" HeaderText="Department" />
                            <asp:TemplateField HeaderText="Actions">
                                <ItemTemplate>
                                    <div class="action-buttons">
                                        <asp:LinkButton ID="btnEdit" runat="server" CommandName="EditStudent" 
                                            CommandArgument='<%# Eval("UserID") %>' CssClass="btn-warning">
                                            ✏️ Edit
                                        </asp:LinkButton>
                                        <asp:LinkButton ID="btnDelete" runat="server" CommandName="DeleteStudent" 
                                            CommandArgument='<%# Eval("UserID") %>' CssClass="btn-danger"
                                            OnClientClick='<%# "return confirmDelete(\"" + Eval("FullName").ToString().Replace("\"", "\\\"") + "\");" %>'>
                                            🗑️ Delete
                                        </asp:LinkButton>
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
    <div id="deleteDialog" class="dialog-overlay" style="display: none; position: fixed; top: 0; left: 0; width: 100%; height: 100%; background: rgba(0,0,0,0.5); z-index: 9999; justify-content: center; align-items: center;">
        <div style="background: white; border-radius: 15px; width: 90%; max-width: 380px; padding: 25px; text-align: center;">
            <div style="font-size: 3em; margin-bottom: 15px;">⚠️</div>
            <div style="font-size: 1.3em; font-weight: 700; color: #1e3c72; margin-bottom: 10px;">Confirm Delete</div>
            <div id="deleteMessage" style="color: #666; margin-bottom: 20px;"></div>
            <div style="display: flex; gap: 10px; justify-content: center;">
                <asp:Button ID="btnConfirmDelete" runat="server" Text="Delete" CssClass="btn-danger" style="padding: 10px 25px; border-radius: 8px;" OnClick="btnConfirmDelete_Click" />
                <button type="button" class="btn-secondary" style="padding: 10px 25px; border-radius: 8px;" onclick="hideDeleteDialog()">Cancel</button>
            </div>
        </div>
    </div>

    <!-- Message Dialog -->
    <div id="messageDialog" class="dialog-overlay" style="display: none; position: fixed; top: 0; left: 0; width: 100%; height: 100%; background: rgba(0,0,0,0.5); z-index: 9999; justify-content: center; align-items: center;">
        <div style="background: white; border-radius: 15px; width: 90%; max-width: 380px; padding: 25px; text-align: center;">
            <div id="msgIcon" style="font-size: 3em; margin-bottom: 15px;">✅</div>
            <div id="msgTitle" style="font-size: 1.3em; font-weight: 700; color: #1e3c72; margin-bottom: 10px;">Success</div>
            <div id="msgMessage" style="color: #666; margin-bottom: 20px;"></div>
            <button type="button" class="btn-primary" style="padding: 10px 25px; border-radius: 8px;" onclick="hideMessageDialog()">OK</button>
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

        var pendingDeleteUserId = null;
        var pendingDeleteUserName = null;

        function confirmDelete(userName) {
            pendingDeleteUserName = userName;
            document.getElementById('deleteMessage').innerHTML = 'Are you sure you want to delete <strong>' + userName + '</strong>? This action cannot be undone.';
            document.getElementById('deleteDialog').style.display = 'flex';
            
            // Set the UserID in the hidden field for server-side processing
            var btnConfirmDelete = document.getElementById('<%= btnConfirmDelete.ClientID %>');
            if (btnConfirmDelete) {
                // The actual UserID is passed through the command argument
                // We'll need to capture it differently - handled by the grid row command
            }
            return false;
        }

        function hideDeleteDialog() {
            document.getElementById('deleteDialog').style.display = 'none';
            pendingDeleteUserId = null;
            pendingDeleteUserName = null;
        }

        function showSuccessDialog(message) {
            document.getElementById('msgIcon').innerHTML = '✅';
            document.getElementById('msgTitle').innerHTML = 'Success!';
            document.getElementById('msgMessage').innerHTML = message;
            document.getElementById('messageDialog').style.display = 'flex';
        }

        function showErrorDialog(message) {
            document.getElementById('msgIcon').innerHTML = '❌';
            document.getElementById('msgTitle').innerHTML = 'Error!';
            document.getElementById('msgMessage').innerHTML = message;
            document.getElementById('messageDialog').style.display = 'flex';
        }

        function hideMessageDialog() {
            document.getElementById('messageDialog').style.display = 'none';
        }

        function confirmReset() {
            return confirm('Are you sure you want to reset the form? All entered data will be lost.');
        }
        
        // Set the pending delete UserID when edit/delete commands are triggered
        function setPendingDelete(userId, userName) {
            pendingDeleteUserId = userId;
            pendingDeleteUserName = userName;
            var hfDeleteUserId = document.getElementById('<%= hfUserID.ClientID %>');
            if (hfDeleteUserId) {
                hfDeleteUserId.value = userId;
            }
            return confirmDelete(userName);
        }
    </script>
</asp:Content>