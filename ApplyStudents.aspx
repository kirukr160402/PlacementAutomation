<%@ Page Title="" Language="C#" MasterPageFile="~/Department.Master" AutoEventWireup="true" CodeBehind="ApplyStudents.aspx.cs" Inherits="Placement_Automation.ApplyStudents" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        /* Additional styles specific to ApplyStudents page */
        .drive-info {
            background: white;
            padding: 25px;
            border-radius: 15px;
            margin-bottom: 25px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            border: 1px solid #e0e7ff;
        }

        .drive-info h3 {
            color: #1a2b4c;
            margin-bottom: 20px;
            font-size: 1.3em;
            border-bottom: 2px solid #f0f4f8;
            padding-bottom: 10px;
        }

        .info-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 20px;
        }

        .info-item {
            padding: 10px;
            background: #f8fafd;
            border-radius: 10px;
        }

        .info-label {
            font-weight: 600;
            color: #6c757d;
            font-size: 0.85em;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .info-value {
            font-size: 1.2em;
            color: #1a2b4c;
            font-weight: 600;
            margin-top: 5px;
        }

        .back-btn {
            background: #6c757d;
            color: white;
            border: none;
            padding: 10px 25px;
            border-radius: 8px;
            cursor: pointer;
            margin-bottom: 20px;
            font-weight: 600;
            transition: all 0.3s ease;
            text-decoration: none;
            display: inline-block;
        }

        .back-btn:hover {
            background: #5a6268;
            transform: translateY(-2px);
            color: white;
            text-decoration: none;
        }

        .search-box {
            margin: 20px 0;
            display: flex;
            gap: 10px;
            background: white;
            padding: 20px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }

        .search-box input {
            flex: 1;
            padding: 12px;
            border: 2px solid #e0e0e0;
            border-radius: 8px;
            font-size: 1em;
            transition: all 0.3s ease;
        }

        .search-box input:focus {
            border-color: #1a2b4c;
            outline: none;
            box-shadow: 0 0 0 3px rgba(26, 43, 76, 0.1);
        }

        .search-box button {
            padding: 12px 25px;
            background: #1a2b4c;
            color: white;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            font-weight: 600;
            transition: all 0.3s ease;
        }

        .search-box button:hover {
            background: #0f1a2f;
            transform: translateY(-2px);
        }

        .btn-clear {
            background: #6c757d;
        }

        .btn-clear:hover {
            background: #5a6268;
        }

        .student-list {
            background: white;
            border-radius: 15px;
            padding: 20px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            overflow-x: auto;
        }

        .gridview {
            width: 100%;
            border-collapse: collapse;
            font-size: 0.95em;
        }

        .gridview th {
            background: #1a2b4c;
            color: white;
            padding: 15px;
            text-align: left;
            font-weight: 600;
            white-space: nowrap;
        }

        .gridview td {
            padding: 12px 15px;
            border-bottom: 1px solid #e0e0e0;
            color: #333;
        }

        .gridview tr:hover {
            background: #f5f5f5;
        }

        .gridview tr:last-child td {
            border-bottom: none;
        }

        .checkbox-cell {
            text-align: center;
        }

        .checkbox-cell input[type="checkbox"] {
            width: 18px;
            height: 18px;
            cursor: pointer;
            accent-color: #1a2b4c;
        }

        .btn-apply {
            background: linear-gradient(135deg, #1a2b4c 0%, #0f1a2f 100%);
            color: white;
            border: none;
            padding: 15px 40px;
            border-radius: 30px;
            font-size: 1.1em;
            font-weight: 600;
            cursor: pointer;
            margin: 20px 0;
            transition: all 0.3s ease;
            width: 100%;
            max-width: 300px;
        }

        .btn-apply:hover {
            transform: translateY(-2px);
            box-shadow: 0 10px 20px rgba(26, 43, 76, 0.3);
        }

        .btn-container {
            text-align: center;
        }

        .message-panel {
            margin: 20px 0;
            padding: 15px;
            border-radius: 10px;
            font-weight: 600;
        }

        .message-success {
            background: #d4edda;
            color: #155724;
            border: 1px solid #c3e6cb;
        }

        .message-error {
            background: #f8d7da;
            color: #721c24;
            border: 1px solid #f5c6cb;
        }

        .select-all {
            margin: 15px 0;
            padding: 15px 20px;
            background: white;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .select-all input {
            width: 18px;
            height: 18px;
            cursor: pointer;
            accent-color: #1a2b4c;
        }

        .select-all label {
            font-weight: 600;
            color: #1a2b4c;
            cursor: pointer;
        }

        .stats-badge {
            background: #e9ecef;
            color: #1a2b4c;
            padding: 5px 10px;
            border-radius: 20px;
            font-size: 0.9em;
            font-weight: 600;
            margin-left: 10px;
        }

        @media screen and (max-width: 768px) {
            .info-grid {
                grid-template-columns: 1fr;
            }
            
            .search-box {
                flex-direction: column;
            }
            
            .gridview {
                font-size: 0.85em;
            }
            
            .gridview th, .gridview td {
                padding: 8px;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div style="margin-bottom: 20px;">
        <a href="DepartmentDashboard.aspx" class="back-btn">← Back to Dashboard</a>
    </div>

    <div class="drive-info">
        <asp:HiddenField ID="hfDriveID" runat="server" />
        <h3>Drive Details</h3>
        <div class="info-grid">
            <div class="info-item">
                <div class="info-label">Company</div>
                <div class="info-value"><asp:Label ID="lblCompany" runat="server" Text="-" /></div>
            </div>
            <div class="info-item">
                <div class="info-label">Date</div>
                <div class="info-value"><asp:Label ID="lblDate" runat="server" Text="-" /></div>
            </div>
            <div class="info-item">
                <div class="info-label">Location</div>
                <div class="info-value"><asp:Label ID="lblLocation" runat="server" Text="-" /></div>
            </div>
            <div class="info-item">
                <div class="info-label">Course</div>
                <div class="info-value"><asp:Label ID="lblCourse" runat="server" Text="-" /></div>
            </div>
            <div class="info-item">
                <div class="info-label">Gender</div>
                <div class="info-value"><asp:Label ID="lblGender" runat="server" Text="-" /></div>
            </div>
        </div>
    </div>

    <div class="search-box">
        <asp:TextBox ID="txtSearch" runat="server" Placeholder="Search by name or register number..." />
        <asp:Button ID="btnSearch" runat="server" Text="Search" OnClick="btnSearch_Click" />
        <asp:Button ID="btnClear" runat="server" Text="Clear" CssClass="btn-clear" OnClick="btnClear_Click" />
    </div>

    <div class="select-all">
        <input type="checkbox" id="chkSelectAll" onclick="selectAll(this)" />
        <label for="chkSelectAll">Select All Students</label>
        <span class="stats-badge" id="studentCount" runat="server">0 students available</span>
    </div>

    <div class="student-list">
        <asp:GridView ID="gvStudents" runat="server" AutoGenerateColumns="False" 
            DataKeyNames="StudentId" CssClass="gridview" GridLines="None" Width="100%"
            OnRowDataBound="gvStudents_RowDataBound" ShowHeaderWhenEmpty="True"
            EmptyDataText="No students available for this drive.">
            <Columns>
                <asp:TemplateField HeaderText="Select">
                    <ItemTemplate>
                        <asp:CheckBox ID="chkSelect" runat="server" CssClass="student-checkbox" />
                    </ItemTemplate>
                    <ItemStyle CssClass="checkbox-cell" Width="50px" />
                    <HeaderStyle Width="50px" />
                </asp:TemplateField>
                <asp:BoundField DataField="RegisterNumber" HeaderText="Register No" />
                <asp:BoundField DataField="FullName" HeaderText="Student Name" />
                <asp:BoundField DataField="Gender" HeaderText="Gender" />
                <asp:BoundField DataField="Year" HeaderText="Year" />
                <asp:BoundField DataField="CGPA" HeaderText="CGPA" DataFormatString="{0:F2}" />
                <asp:BoundField DataField="MobileNumber" HeaderText="Mobile" />
                <asp:BoundField DataField="Email" HeaderText="Email" />
            </Columns>
            <EmptyDataTemplate>
                <div style="text-align: center; padding: 30px; color: #6c757d;">
                    <i style="font-size: 48px; display: block; margin-bottom: 10px;">📋</i>
                    No students available for this drive.
                </div>
            </EmptyDataTemplate>
        </asp:GridView>
    </div>

    <div class="btn-container">
        <asp:Button ID="btnApply" runat="server" Text="Apply Selected Students" CssClass="btn-apply" OnClick="btnApply_Click" />
    </div>

    <asp:Panel ID="pnlMessage" runat="server" Visible="false" CssClass="message-panel">
        <asp:Label ID="lblMessage" runat="server" />
    </asp:Panel>

    <script type="text/javascript">
        function selectAll(selectAllCheckbox) {
            var checkboxes = document.getElementsByClassName('student-checkbox');
            for (var i = 0; i < checkboxes.length; i++) {
                checkboxes[i].checked = selectAllCheckbox.checked;
            }
        }

        // Update select all checkbox based on individual checkboxes
        function updateSelectAll() {
            var checkboxes = document.getElementsByClassName('student-checkbox');
            var selectAllCheckbox = document.getElementById('chkSelectAll');
            if (checkboxes.length > 0) {
                var allChecked = true;
                for (var i = 0; i < checkboxes.length; i++) {
                    if (!checkboxes[i].checked) {
                        allChecked = false;
                        break;
                    }
                }
                selectAllCheckbox.checked = allChecked;
            }
        }

        // Attach event listeners to all checkboxes
        document.addEventListener('DOMContentLoaded', function() {
            var checkboxes = document.getElementsByClassName('student-checkbox');
            for (var i = 0; i < checkboxes.length; i++) {
                checkboxes[i].addEventListener('click', updateSelectAll);
            }
        });
    </script>
</asp:Content>