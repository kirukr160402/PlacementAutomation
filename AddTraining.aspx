<%@ Page Title="Add Training" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="AddTraining.aspx.cs" Inherits="Placement_Automation.AddTraining" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <title>Training Management - Placement Portal</title>
    <style type="text/css">
        .container {
            max-width: 1400px;
            margin: 0 auto;
            background: white;
            border-radius: 20px;
            box-shadow: 0 20px 60px rgba(0, 0, 0, 0.3);
            overflow: hidden;
        }
        .header {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
            padding: 30px 40px;
            text-align: center;
        }
        .header h2 {
            font-size: 2.2em;
            margin-bottom: 10px;
            font-weight: 600;
        }
        .header p {
            font-size: 1.1em;
            opacity: 0.9;
        }
        .form-body {
            padding: 40px;
            background: #ffffff;
        }
        
        /* Tab Styles */
        .tab-container {
            background: #f5f9ff;
            padding: 20px 20px 0 20px;
            border-bottom: 2px solid #e0e7ff;
            overflow-x: auto;
            overflow-y: hidden;
            white-space: nowrap;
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
            white-space: nowrap;
        }
        .tab-btn.active {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
            transform: translateY(-2px);
        }
        .tab-btn:hover:not(.active) {
            background: #e3f2fd;
        }
        .tab-content {
            display: none;
            padding: 25px;
        }
        .tab-content.active {
            display: block;
        }

        .filter-section {
            background: linear-gradient(135deg, #f5f9ff 0%, #e3f2fd 100%);
            padding: 25px;
            border-radius: 15px;
            margin-bottom: 30px;
            border: 2px solid #e0e7ff;
        }
        .filter-title {
            font-weight: 700;
            margin-bottom: 20px;
            color: #1e3c72;
            font-size: 1.2em;
            display: flex;
            align-items: center;
        }
        .filter-title i {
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
        .filter-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 20px;
        }
        @media screen and (max-width: 768px) {
            .filter-grid { grid-template-columns: 1fr; }
        }
        
        .form-section {
            background: white;
            border: 2px solid #e0e7ff;
            border-radius: 15px;
            padding: 25px;
            margin-bottom: 30px;
        }
        .form-section h3 {
            color: #1e3c72;
            margin-bottom: 25px;
            font-size: 1.3em;
            display: flex;
            align-items: center;
        }
        .form-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 25px;
        }
        @media screen and (max-width: 768px) {
            .form-grid { grid-template-columns: 1fr; }
            .form-body { padding: 25px; }
            .header { padding: 25px 20px; }
            .header h2 { font-size: 1.8em; }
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
        .form-control {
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
        .form-control:focus {
            border-color: #1976d2;
            box-shadow: 0 0 0 4px rgba(25, 118, 210, 0.1);
        }
        .date-picker {
            display: flex;
            gap: 10px;
        }
        .calendar-button {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
            border: none;
            border-radius: 12px;
            padding: 0 20px;
            cursor: pointer;
            font-size: 1.2em;
        }
        .counter-badge {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
            padding: 8px 20px;
            border-radius: 30px;
            font-weight: 600;
            display: inline-block;
            margin-left: 10px;
        }
        .student-selection-section {
            background: linear-gradient(135deg, #f5f9ff 0%, #e3f2fd 100%);
            padding: 25px;
            border-radius: 15px;
            margin: 30px 0;
            border: 2px solid #e0e7ff;
        }
        .student-table-container {
            overflow-x: auto;
            border-radius: 12px;
            border: 2px solid #e0e7ff;
            background: white;
            margin-top: 15px;
        }
        .student-table {
            width: 100%;
            border-collapse: collapse;
        }
        .student-table th {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
            padding: 12px;
            font-weight: 600;
            text-align: left;
            position: sticky;
            top: 0;
        }
        .student-table td {
            padding: 10px 12px;
            border-bottom: 1px solid #e0e7ff;
        }
        .student-table tr:hover {
            background: #f5f9ff;
        }
        .attendance-table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 20px;
            border: 2px solid #e0e7ff;
            border-radius: 12px;
            overflow: hidden;
        }
        .attendance-table th {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
            padding: 12px;
            font-weight: 600;
        }
        .attendance-table td {
            padding: 12px;
            border-bottom: 1px solid #e0e7ff;
        }
        .btn {
            padding: 12px 30px;
            border: none;
            border-radius: 50px;
            font-size: 1em;
            font-weight: 600;
            cursor: pointer;
            min-width: 150px;
            transition: all 0.3s ease;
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
            background: linear-gradient(135deg, #1e7e34 0%, #28a745 100%);
            color: white;
        }
        .btn-success:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 15px rgba(40, 167, 69, 0.3);
        }
        .btn-danger {
            background: linear-gradient(135deg, #bd2130 0%, #dc3545 100%);
            color: white;
            padding: 8px 20px;
            font-size: 0.9em;
            min-width: auto;
        }
        .btn-danger:hover {
            transform: translateY(-2px);
        }
        .btn-info {
            background: linear-gradient(135deg, #138496 0%, #17a2b8 100%);
            color: white;
            padding: 6px 15px;
            font-size: 0.85em;
            min-width: auto;
        }
        .btn-info:hover {
            transform: translateY(-2px);
        }
        .btn-sm {
            padding: 6px 15px;
            font-size: 0.85em;
            min-width: auto;
        }
        .btn-reset {
            background: white;
            color: #1976d2;
            border: 2px solid #1976d2;
            padding: 12px 30px;
            border-radius: 50px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
        }
        .btn-reset:hover {
            background: #e3f2fd;
            transform: translateY(-2px);
        }
        .button-section {
            margin-top: 35px;
            display: flex;
            gap: 20px;
            align-items: center;
            flex-wrap: wrap;
            justify-content: flex-end;
        }
        .required::after {
            content: " *";
            color: #dc3545;
            font-weight: bold;
        }
        .select-all-container {
            margin-bottom: 15px;
            display: flex;
            align-items: center;
            gap: 15px;
            padding: 10px;
            background: white;
            border-radius: 10px;
        }
        .field-note {
            background: #e3f2fd;
            border-radius: 30px;
            padding: 10px 20px;
            font-size: 0.9em;
            color: #003366;
            margin-top: 20px;
        }
        .field-validation-error {
            color: #dc3545;
            font-size: 0.75em;
            margin-top: 4px;
            display: none;
        }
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
            max-width: 600px;
            padding: 25px;
            text-align: center;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.2);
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
            font-size: 1em;
            min-width: 120px;
        }
        .dialog-btn-primary {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
        }
        .dialog-btn-success {
            background: #28a745;
            color: white;
        }
        .msg {
            padding: 15px 20px;
            border-radius: 12px;
            margin-bottom: 30px;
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
        .trainings-grid {
            max-height: 500px;
            overflow-y: auto;
            border: 2px solid #e0e7ff;
            border-radius: 12px;
            background: white;
        }
        .trainings-grid table {
            width: 100%;
            border-collapse: collapse;
        }
        .trainings-grid th {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
            padding: 12px;
            position: sticky;
            top: 0;
            font-weight: 600;
        }
        .trainings-grid td {
            padding: 10px 12px;
            border-bottom: 1px solid #e0e7ff;
        }
        .search-box {
            display: flex;
            gap: 15px;
            align-items: flex-end;
            flex-wrap: wrap;
            margin-bottom: 20px;
        }
        .search-box .form-group {
            flex: 2;
            margin: 0;
        }
    </style>
    
    <script type="text/javascript">
    function showCalendar(textBoxId) {
        var textBox = document.getElementById(textBoxId);
        var dateStr = prompt("Enter date (DD-MMM-YYYY format, e.g., 15-Jan-2024):", textBox.value);
        if (dateStr != null && dateStr != "") {
            textBox.value = dateStr;
        }
    }
    
    function hideDialog() {
        document.getElementById('simpleDialog').style.display = 'none';
    }
    
    function confirmReset() {
        return confirm('Are you sure you want to reset the form? All entered data will be lost.');
    }
    
    function showStudentListDialog(title) {
        document.getElementById('studentListDialog').style.display = 'flex';
        document.getElementById('popupTitle').innerHTML = title;
    }
    
    function hideStudentListDialog() {
        document.getElementById('studentListDialog').style.display = 'none';
    }
    
    function switchTab(tabName) {
        var tabAdd = document.getElementById('tabAdd');
        var tabView = document.getElementById('tabView');
        var tabAddContent = document.getElementById('tabAddContent');
        var tabViewContent = document.getElementById('tabViewContent');
        
        if (!tabAdd || !tabView || !tabAddContent || !tabViewContent) return;
        
        tabAdd.classList.remove('active');
        tabView.classList.remove('active');
        tabAddContent.classList.remove('active');
        tabViewContent.classList.remove('active');
        
        if (tabName === 'add') {
            tabAdd.classList.add('active');
            tabAddContent.classList.add('active');
        } else {
            tabView.classList.add('active');
            tabViewContent.classList.add('active');
        }
        
        // Save the active tab to hidden field
        var hfActiveTab = document.getElementById('<%= hfActiveTab.ClientID %>');
        if (hfActiveTab) {
            hfActiveTab.value = tabName;
        }
    }
    
    function toggleStudentSelection(selectAllCheckbox) {
        var checkboxes = document.querySelectorAll('.student-table input[type="checkbox"]');
        for (var i = 0; i < checkboxes.length; i++) {
            checkboxes[i].checked = selectAllCheckbox.checked;
        }
    }
    
    // Restore active tab on page load
    function restoreActiveTab() {
        var hfActiveTab = document.getElementById('<%= hfActiveTab.ClientID %>');
        if (hfActiveTab && hfActiveTab.value && hfActiveTab.value !== 'add') {
            switchTab(hfActiveTab.value);
        }
    }
    
    // Run restore on page load
    document.addEventListener('DOMContentLoaded', function() {
        restoreActiveTab();
    });
</script>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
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

    <div class="container">
        <div class="header">
            <h2>📚 Training Management</h2>
            <p>Add and manage training sessions for students</p>
        </div>

        <!-- Tab Navigation -->
        <div class="tab-container">
            <div class="tab-buttons">
                <button type="button" id="tabAdd" class="tab-btn active" onclick="switchTab('add')">➕ Add Training Session</button>
                <button type="button" id="tabView" class="tab-btn" onclick="switchTab('view')">📋 View Trainings</button>
            </div>
        </div>

        <div class="form-body">
            <!-- ===== TAB 1: ADD TRAINING ===== -->
            <div id="tabAddContent" class="tab-content active">
                <!-- Training Details Form -->
                <div class="form-section">
                    <h3><i>📝</i> Training Session Details</h3>
                    <div class="form-grid">
                        <div class="form-group">
                            <label><i>📌</i> <span class="required">Training Title</span></label>
                            <asp:TextBox ID="txtTrainingTitle" runat="server" CssClass="form-control" placeholder="Enter training title"></asp:TextBox>
                            <asp:RequiredFieldValidator ID="rfvTrainingTitle" runat="server" 
                                ControlToValidate="txtTrainingTitle" ErrorMessage="Training Title is required"
                                ValidationGroup="SaveTraining" Display="Dynamic" SetFocusOnError="true" CssClass="field-validation-error"></asp:RequiredFieldValidator>
                        </div>
                        <div class="form-group">
                            <label><i>👤</i> <span class="required">Resource Person</span></label>
                            <asp:TextBox ID="txtResourcePerson" runat="server" CssClass="form-control" placeholder="Enter resource person name"></asp:TextBox>
                            <asp:RequiredFieldValidator ID="rfvResourcePerson" runat="server" 
                                ControlToValidate="txtResourcePerson" ErrorMessage="Resource Person is required"
                                ValidationGroup="SaveTraining" Display="Dynamic" SetFocusOnError="true" CssClass="field-validation-error"></asp:RequiredFieldValidator>
                        </div>
                        <div class="form-group">
                            <label><i>📅</i> <span class="required">From Date</span></label>
                            <div class="date-picker">
                                <asp:TextBox ID="txtFromDate" runat="server" CssClass="form-control" placeholder="DD-MMM-YYYY"></asp:TextBox>
                                <button type="button" class="calendar-button" onclick="showCalendar('<%= txtFromDate.ClientID %>')">📅</button>
                            </div>
                            <asp:RequiredFieldValidator ID="rfvFromDate" runat="server" 
                                ControlToValidate="txtFromDate" ErrorMessage="From Date is required"
                                ValidationGroup="SaveTraining" Display="Dynamic" SetFocusOnError="true" CssClass="field-validation-error"></asp:RequiredFieldValidator>
                        </div>
                        <div class="form-group">
                            <label><i>📅</i> <span class="required">To Date</span></label>
                            <div class="date-picker">
                                <asp:TextBox ID="txtToDate" runat="server" CssClass="form-control" placeholder="DD-MMM-YYYY"></asp:TextBox>
                                <button type="button" class="calendar-button" onclick="showCalendar('<%= txtToDate.ClientID %>')">📅</button>
                            </div>
                            <asp:RequiredFieldValidator ID="rfvToDate" runat="server" 
                                ControlToValidate="txtToDate" ErrorMessage="To Date is required"
                                ValidationGroup="SaveTraining" Display="Dynamic" SetFocusOnError="true" CssClass="field-validation-error"></asp:RequiredFieldValidator>
                        </div>
                        <div class="form-group">
                            <label><i>🏛️</i> <span class="required">Academic Year</span></label>
                            <asp:DropDownList ID="ddlAcademicYear" runat="server" CssClass="form-control"></asp:DropDownList>
                            <asp:RequiredFieldValidator ID="rfvAcademicYear" runat="server" 
                                ControlToValidate="ddlAcademicYear" ErrorMessage="Academic Year is required"
                                ValidationGroup="SaveTraining" Display="Dynamic" SetFocusOnError="true" InitialValue="" CssClass="field-validation-error"></asp:RequiredFieldValidator>
                        </div>
                        <div class="form-group">
                            <label><i>📖</i> <span class="required">Semester</span></label>
                            <asp:DropDownList ID="ddlSemester" runat="server" CssClass="form-control"></asp:DropDownList>
                            <asp:RequiredFieldValidator ID="rfvSemester" runat="server" 
                                ControlToValidate="ddlSemester" ErrorMessage="Semester is required"
                                ValidationGroup="SaveTraining" Display="Dynamic" SetFocusOnError="true" InitialValue="" CssClass="field-validation-error"></asp:RequiredFieldValidator>
                        </div>
                        <div class="form-group">
                            <label><i>📍</i> <span class="required">Venue</span></label>
                            <asp:TextBox ID="txtVenue" runat="server" CssClass="form-control" placeholder="Enter venue"></asp:TextBox>
                            <asp:RequiredFieldValidator ID="rfvVenue" runat="server" 
                                ControlToValidate="txtVenue" ErrorMessage="Venue is required"
                                ValidationGroup="SaveTraining" Display="Dynamic" SetFocusOnError="true" CssClass="field-validation-error"></asp:RequiredFieldValidator>
                        </div>
                        <div class="form-group">
                            <label><i>👥</i> Selected Students</label>
                            <div style="display: flex; align-items: center;">
                                <span class="counter-badge">
                                    <asp:Label ID="lblBeneficiaries" runat="server" Text="0"></asp:Label>
                                </span>
                                <asp:HiddenField ID="hdnBeneficiaries" runat="server" Value="0" />
                                <asp:HiddenField ID="hfActiveTab" runat="server" Value="add" />
                            </div>
                            <asp:CustomValidator ID="cvBeneficiaries" runat="server" 
                                ErrorMessage="Please select at least one student"
                                OnServerValidate="cvBeneficiaries_ServerValidate" 
                                ValidationGroup="SaveTraining" Display="Dynamic" CssClass="field-validation-error"></asp:CustomValidator>
                        </div>
                    </div>
                </div>

                <!-- Student Selection Section with GridView -->
                <div class="student-selection-section">
                    <h4><i>👥</i> Select Students for Training</h4>
                    
                    <!-- Filter for Student Grid -->
                    <div class="search-box">
                        <div class="form-group">
                            <label><i>🔍</i> Search by Name or Roll No</label>
                            <asp:TextBox ID="txtSearchStudent" runat="server" CssClass="form-control" placeholder="Type to search..."></asp:TextBox>
                        </div>
                        <asp:Button ID="btnSearch" runat="server" Text="🔍 Search" CssClass="btn btn-primary btn-sm" OnClick="btnSearch_Click" CausesValidation="false" />
                        <asp:Button ID="btnResetSearch" runat="server" Text="Reset" CssClass="btn-reset btn-sm" OnClick="btnResetSearch_Click" CausesValidation="false" />
                    </div>
                    
                    <!-- Students GridView with Checkboxes -->
                    <div class="select-all-container">
                        <label>
                            <input type="checkbox" id="chkSelectAll" onclick="toggleStudentSelection(this)" />
                            <strong>Select All Students</strong>
                        </label>
                        <asp:Button ID="btnAddSelected" runat="server" Text="➕ Add Selected Students" 
                            CssClass="btn btn-success btn-sm" OnClick="btnAddSelected_Click" CausesValidation="false" />
                    </div>
                    
                    <div class="student-table-container">
                        <asp:GridView ID="gvAvailableStudents" runat="server" AutoGenerateColumns="false" 
                            CssClass="student-table" DataKeyNames="StudentID" 
                            AllowPaging="true" PageSize="10" OnPageIndexChanging="gvAvailableStudents_PageIndexChanging"
                            EmptyDataText="No students found">
                            <Columns>
                                <asp:TemplateField HeaderText="Select">
                                    <ItemTemplate>
                                        <asp:CheckBox ID="chkSelectStudent" runat="server" />
                                    </ItemTemplate>
                                </asp:TemplateField>
                                <asp:BoundField DataField="Roll_No" HeaderText="Roll No" />
                                <asp:BoundField DataField="Register_No" HeaderText="Register No" />
                                <asp:BoundField DataField="FullName" HeaderText="Student Name" />
                                <asp:BoundField DataField="Course" HeaderText="Course" />
                                <asp:BoundField DataField="Department" HeaderText="Department" />
                                <asp:BoundField DataField="Year" HeaderText="Year" />
                                <asp:BoundField DataField="Batch" HeaderText="Batch" />
                            </Columns>
                            <PagerStyle CssClass="grid-pager" />
                        </asp:GridView>
                    </div>
                </div>

                <!-- Attendance List Table -->
                <h4 style="color: #1e3c72; margin: 25px 0 15px 0; display: flex; align-items: center;">
                    <i style="background: #1976d2; color: white; width: 30px; height: 30px; border-radius: 8px; display: inline-flex; align-items: center; justify-content: center; margin-right: 10px;">📋</i>
                    Selected Students List 
                    <span class="counter-badge" style="margin-left: 15px;">
                        <asp:Label ID="lblAttendanceCount" runat="server" Text="0"></asp:Label>
                    </span>
                </h4>
                
                <asp:GridView ID="gvAttendance" runat="server" AutoGenerateColumns="false" CssClass="attendance-table"
                    DataKeyNames="StudentID" OnRowCommand="gvAttendance_RowCommand" 
                    EmptyDataText="No students selected. Please select students from the list above." 
                    ShowHeaderWhenEmpty="true">
                    <Columns>
                        <asp:BoundField DataField="Roll_No" HeaderText="Roll No" />
                        <asp:BoundField DataField="Register_No" HeaderText="Register No" />
                        <asp:BoundField DataField="FullName" HeaderText="Student Name" />
                        <asp:BoundField DataField="Course" HeaderText="Course" />
                        <asp:BoundField DataField="Department" HeaderText="Department" />
                        <asp:BoundField DataField="Year" HeaderText="Year" />
                        <asp:BoundField DataField="Batch" HeaderText="Batch" />
                        <asp:TemplateField HeaderText="Action" ItemStyle-Width="100px">
                            <ItemTemplate>
                                <asp:Button ID="btnRemove" runat="server" Text="Remove" CssClass="btn btn-danger btn-sm" 
                                    CommandName="RemoveStudent" CommandArgument='<%# Eval("StudentID") %>' 
                                    OnClientClick="return confirm('Remove this student from the list?');" 
                                    CausesValidation="false" />
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                </asp:GridView>

                <!-- Button Section -->
                <div class="button-section">
                    <asp:Button ID="btnSaveTraining" runat="server" Text="Save Training Session" 
                        CssClass="btn btn-primary" OnClick="btnSaveTraining_Click" ValidationGroup="SaveTraining" />
                    <asp:Button ID="btnClear" runat="server" Text="Reset Form" CssClass="btn-reset" 
                        OnClick="btnClear_Click" OnClientClick="return confirmReset();" CausesValidation="false" />
                </div>

                <div class="field-note">
                    <span>ℹ️</span> Fields marked with <span style="color: #dc3545; font-weight: bold;">*</span> are required
                </div>

                <asp:HiddenField ID="hdnSessionID" runat="server" Value="0" />
            </div>

            <!-- ===== TAB 2: VIEW TRAININGS ===== -->
            <div id="tabViewContent" class="tab-content">
                <!-- Filter Section -->
                <div class="filter-section">
                    <div class="filter-title">
                        <i>🔍</i> Filter Trainings
                    </div>
                    <div class="filter-grid">
                        <div class="form-group">
                            <label><i>📅</i> Academic Year</label>
                            <asp:DropDownList ID="ddlFilterAcademicYear" runat="server" CssClass="form-control" 
                                AutoPostBack="true" OnSelectedIndexChanged="ddlFilter_SelectedIndexChanged">
                                <asp:ListItem Text="-- Select Academic Year --" Value=""></asp:ListItem>
                            </asp:DropDownList>
                        </div>
                        <div class="form-group">
                            <label><i>📖</i> Semester</label>
                            <asp:DropDownList ID="ddlFilterSemester" runat="server" CssClass="form-control" 
                                AutoPostBack="true" OnSelectedIndexChanged="ddlFilter_SelectedIndexChanged">
                                <asp:ListItem Text="-- Select Semester --" Value=""></asp:ListItem>
                            </asp:DropDownList>
                        </div>
                    </div>
                </div>

                <!-- Existing Trainings Display -->
                <div class="trainings-grid">
                    <asp:GridView ID="gvExistingTrainings" runat="server" AutoGenerateColumns="false" Width="100%" 
                        CssClass="student-table" GridLines="None" ShowHeaderWhenEmpty="true" 
                        OnRowCommand="gvExistingTrainings_RowCommand" AllowPaging="true" PageSize="10"
                        OnPageIndexChanging="gvExistingTrainings_PageIndexChanging"
                        EmptyDataText="No trainings found for the selected period">
                        <Columns>
                            <asp:BoundField DataField="Training_Title" HeaderText="Training Title" />
                            <asp:BoundField DataField="Resource_Person" HeaderText="Resource Person" />
                            <asp:BoundField DataField="From" HeaderText="From Date" DataFormatString="{0:dd-MMM-yyyy}" />
                            <asp:BoundField DataField="To" HeaderText="To Date" DataFormatString="{0:dd-MMM-yyyy}" />
                            <asp:BoundField DataField="Venue" HeaderText="Venue" />
                            <asp:TemplateField HeaderText="Beneficiaries" ItemStyle-HorizontalAlign="Center">
                                <ItemTemplate>
                                    <asp:Button ID="btnViewStudents" runat="server" 
                                        Text='<%# "View (" + Eval("No_Of_Beneficiaries") + ")" %>' 
                                        CssClass="btn btn-info btn-sm"
                                        CommandName="ViewStudents" 
                                        CommandArgument='<%# Eval("SessionID") %>' />
                                </ItemTemplate>
                            </asp:TemplateField>
                        </Columns>
                        <PagerStyle CssClass="grid-pager" />
                    </asp:GridView>
                </div>
              <!-- Student List Popup Dialog -->
<div id="studentListDialog" class="dialog-overlay" style="display: none;">
    <div class="dialog-box" style="max-width: 1000px; width: 95%;">
        <div class="dialog-icon">👥</div>
        <div class="dialog-title" id="popupTitle">Training Beneficiaries</div>
        <div class="dialog-message" style="max-height: 500px; overflow-y: auto;">
            <asp:GridView ID="gvPopupStudents" runat="server" AutoGenerateColumns="false" 
                CssClass="student-table" GridLines="None" Width="100%"
                EmptyDataText="No students found">
                <Columns>
                    <asp:BoundField DataField="SNo" HeaderText="S.No" />
                    <asp:BoundField DataField="Register_No" HeaderText="Register No" />
                    <asp:BoundField DataField="Roll_No" HeaderText="Roll No" />
                    <asp:BoundField DataField="FullName" HeaderText="Student Name" />
                    <asp:BoundField DataField="Course" HeaderText="Course" />
                    <asp:BoundField DataField="Department" HeaderText="Department" />
                    <asp:BoundField DataField="Year" HeaderText="Year" />
                    <asp:BoundField DataField="Batch" HeaderText="Batch" />
                </Columns>
                <PagerStyle CssClass="grid-pager" />
            </asp:GridView>
        </div>
        <div class="dialog-buttons">
            <button type="button" class="dialog-btn dialog-btn-primary" onclick="hideStudentListDialog()">Close</button>
        </div>
    </div>
</div>  
            </div>
        </div>
    </div>
</asp:Content>