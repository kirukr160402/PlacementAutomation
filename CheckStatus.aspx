<%@ Page Title="Check Status" Language="C#" MasterPageFile="~/Department.Master" AutoEventWireup="true" CodeBehind="CheckStatus.aspx.cs" Inherits="Placement_Automation.CheckStatus" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <title>Check Selection Status - Placement Portal</title>
    <style type="text/css">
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
            padding: 30px 40px;
            text-align: center;
        }

        .header h2 {
            font-size: 2.2em;
            margin-bottom: 10px;
            font-weight: 600;
        }

        .form-body {
            padding: 40px;
            background: #ffffff;
        }

        .filter-section {
            background: #f5f9ff;
            padding: 25px;
            border-radius: 15px;
            border: 2px solid #e0e7ff;
            margin-bottom: 30px;
        }

        .form-grid-2 {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 25px;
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
        }

        .form-control {
            padding: 12px 16px;
            border: 2px solid #e0e7ff;
            border-radius: 12px;
            font-size: 1em;
            transition: all 0.3s ease;
            background: white;
        }

        .form-control:focus {
            border-color: #1976d2;
            box-shadow: 0 0 0 4px rgba(25, 118, 210, 0.1);
            outline: none;
        }

        .btn-primary {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
            border: none;
            padding: 12px 30px;
            border-radius: 50px;
            font-size: 1em;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            box-shadow: 0 4px 15px rgba(25, 118, 210, 0.3);
        }

        .btn-primary:hover {
            background: linear-gradient(135deg, #002244 0%, #1565c0 100%);
            transform: translateY(-2px);
        }

        .drive-info-card {
            background: white;
            padding: 20px;
            border-radius: 12px;
            border: 2px solid #e0e7ff;
            margin: 20px 0;
        }

        .info-row {
            display: flex;
            margin-bottom: 10px;
            padding: 8px;
            border-bottom: 1px solid #f0f0f0;
        }

        .info-label {
            font-weight: 600;
            color: #1e3c72;
            width: 150px;
        }

        .info-value {
            color: #333;
            flex: 1;
        }

        .status-summary {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 20px;
            margin: 25px 0;
        }

        .summary-card {
            background: #f5f9ff;
            padding: 20px;
            border-radius: 12px;
            border: 2px solid #e0e7ff;
            text-align: center;
        }

        .summary-card h4 {
            color: #1e3c72;
            margin-bottom: 10px;
            font-size: 1.1em;
        }

        .summary-card .number {
            font-size: 2.5em;
            font-weight: 700;
            color: #1976d2;
        }

        .rounds-container {
            background: #f5f9ff;
            padding: 25px;
            border-radius: 15px;
            border: 2px solid #e0e7ff;
            margin: 20px 0;
        }

        .round-tabs {
            display: flex;
            gap: 10px;
            margin-bottom: 20px;
            flex-wrap: wrap;
        }

        .round-tab {
            padding: 10px 25px;
            background: white;
            border: 2px solid #e0e7ff;
            border-radius: 30px;
            font-weight: 600;
            color: #1e3c72;
            cursor: pointer;
            transition: all 0.3s ease;
            text-decoration: none;
            display: inline-block;
        }

        .round-tab.active {
            background: #1976d2;
            color: white;
            border-color: #1976d2;
        }

        .round-tab:hover:not(.active) {
            background: #e3f2fd;
        }

        .student-table-container {
            overflow-x: auto;
            border-radius: 12px;
            border: 2px solid #e0e7ff;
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
            padding: 15px 12px;
            font-weight: 600;
            text-align: left;
        }

        .student-table td {
            padding: 12px;
            border-bottom: 1px solid #e0e7ff;
        }

        .student-table tr:hover {
            background: #f5f9ff;
        }

        .status-badge {
            display: inline-block;
            padding: 4px 12px;
            border-radius: 20px;
            font-size: 0.85em;
            font-weight: 600;
        }

        .status-placed {
            background: #28a745;
            color: white;
            border: 1px solid #28a745;
        }

        .status-selected {
            background: #17a2b8;
            color: white;
            border: 1px solid #17a2b8;
        }

        .status-rejected {
            background: #dc3545;
            color: white;
            border: 1px solid #dc3545;
        }

        .status-pending {
            background: #ffc107;
            color: #856404;
            border: 1px solid #ffc107;
        }

        .offer-link {
            color: #28a745;
            text-decoration: none;
            font-weight: 500;
            display: inline-flex;
            align-items: center;
            gap: 5px;
        }

        .offer-link:hover {
            text-decoration: underline;
        }

        .msg {
            padding: 15px 20px;
            border-radius: 12px;
            margin-bottom: 30px;
        }

        .msg.info {
            background: #d1ecf1;
            border-left: 6px solid #17a2b8;
            color: #0c5460;
        }

        .department-filter {
            display: flex;
            gap: 15px;
            align-items: center;
            margin: 20px 0;
            flex-wrap: wrap;
        }

        .department-filter label {
            font-weight: 600;
            color: #1e3c72;
        }

        .department-filter select {
            padding: 8px 16px;
            border: 2px solid #e0e7ff;
            border-radius: 8px;
            min-width: 200px;
        }

        .export-btn {
            background: #28a745;
            color: white;
            border: none;
            padding: 10px 20px;
            border-radius: 8px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            margin-left: auto;
        }

        .export-btn:hover {
            background: #218838;
            transform: translateY(-2px);
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="container">
        <div class="header">
            <h2>📊 Selection Status Check</h2>
            <p>View round-wise selection status for department coordinators</p>
        </div>

        <div class="form-body">
            <!-- Message Panel -->
            <asp:Panel ID="pnlMessage" runat="server" Visible="false" CssClass="msg info">
                <asp:Label ID="lblMessage" runat="server" />
            </asp:Panel>

            <!-- Filter Section -->
            <div class="filter-section">
                <h3 style="color: #1e3c72; margin-bottom: 20px;">Select Drive</h3>
                
                <div class="form-grid-2">
                    <div class="form-group">
                        <label><i>🏢</i> Company</label>
                        <asp:DropDownList ID="ddlCompany" runat="server" CssClass="form-control" 
                            AutoPostBack="true" OnSelectedIndexChanged="ddlCompany_SelectedIndexChanged">
                            <asp:ListItem Text="-- Select Company --" Value=""></asp:ListItem>
                        </asp:DropDownList>
                    </div>

                    <div class="form-group">
                        <label><i>📅</i> Drive</label>
                        <asp:DropDownList ID="ddlDrive" runat="server" CssClass="form-control" 
                            AutoPostBack="true" OnSelectedIndexChanged="ddlDrive_SelectedIndexChanged">
                            <asp:ListItem Text="-- Select Drive --" Value=""></asp:ListItem>
                        </asp:DropDownList>
                    </div>
                </div>

                <!-- Drive Info Card -->
                <asp:Panel ID="pnlDriveInfo" runat="server" CssClass="drive-info-card" Visible="false">
                    <div class="info-row">
                        <span class="info-label">Company:</span>
                        <span class="info-value"><asp:Label ID="lblCompany" runat="server"></asp:Label></span>
                    </div>
                    <div class="info-row">
                        <span class="info-label">Location:</span>
                        <span class="info-value"><asp:Label ID="lblLocation" runat="server"></asp:Label></span>
                    </div>
                    <div class="info-row">
                        <span class="info-label">Package:</span>
                        <span class="info-value"><asp:Label ID="lblPackage" runat="server"></asp:Label> LPA</span>
                    </div>
                    <div class="info-row">
                        <span class="info-label">Eligible Departments:</span>
                        <span class="info-value"><asp:Label ID="lblDepartments" runat="server"></asp:Label></span>
                    </div>
                    <div class="info-row">
                        <span class="info-label">Total Applicants:</span>
                        <span class="info-value"><asp:Label ID="lblTotalApplicants" runat="server"></asp:Label></span>
                    </div>
                </asp:Panel>
            </div>

            <!-- Department Filter -->
            <asp:Panel ID="pnlDepartmentFilter" runat="server" Visible="false" CssClass="department-filter">
                <label>Filter by Department:</label>
                <asp:DropDownList ID="ddlDepartment" runat="server" AutoPostBack="true" OnSelectedIndexChanged="ddlDepartment_SelectedIndexChanged">
                    <asp:ListItem Text="All Departments" Value=""></asp:ListItem>
                </asp:DropDownList>
                
                <asp:Button ID="btnExport" runat="server" Text="📥 Export to Excel" CssClass="export-btn" OnClick="btnExport_Click" />
            </asp:Panel>

            <!-- Status Summary -->
            <asp:Panel ID="pnlSummary" runat="server" Visible="false">
                <div class="status-summary">
                    <div class="summary-card">
                        <h4>Total Students</h4>
                        <div class="number" id="totalCount">0</div>
                    </div>
                    <div class="summary-card">
                        <h4>Placed</h4>
                        <div class="number" id="placedCount">0</div>
                    </div>
                    <div class="summary-card">
                        <h4>Selected (Final Round)</h4>
                        <div class="number" id="selectedCount">0</div>
                    </div>
                </div>

                <!-- Round Tabs -->
                <div class="rounds-container">
                    <h4 style="color: #1e3c72; margin-bottom: 15px;">Round-wise Selection Status</h4>
                    
                    <div class="round-tabs">
                        <asp:Repeater ID="rptRoundTabs" runat="server" OnItemCommand="rptRoundTabs_ItemCommand">
                            <ItemTemplate>
                                <asp:LinkButton ID="btnRoundTab" runat="server" 
                                    Text='<%# Eval("DisplayText") %>' 
                                    CommandName="SelectRound"
                                    CommandArgument='<%# Eval("RoundName") %>'
                                    CssClass='<%# GetTabClass(Eval("RoundName").ToString()) %>'>
                                </asp:LinkButton>
                            </ItemTemplate>
                        </asp:Repeater>
                    </div>
                </div>

                <!-- Student List -->
                <div class="student-table-container">
                    <asp:GridView ID="gvStudents" runat="server" AutoGenerateColumns="false" 
                        CssClass="student-table" GridLines="None" ShowHeaderWhenEmpty="true" 
                        EmptyDataText="No students found for this round"
                        DataKeyNames="StudentId">
                        <Columns>
                            <asp:BoundField DataField="StudentName" HeaderText="Student Name" />
                            <asp:BoundField DataField="Department" HeaderText="Department" />
                            <asp:BoundField DataField="Semester" HeaderText="Year" />
                            <asp:BoundField DataField="CGPA" HeaderText="CGPA" />
                            <asp:TemplateField HeaderText="Status">
                                <ItemTemplate>
                                    <asp:Label ID="lblStatus" runat="server" 
                                        Text='<%# Eval("Status") %>' 
                                        CssClass='<%# GetStatusClass(Eval("Status").ToString()) %>'></asp:Label>
                                </ItemTemplate>
                            </asp:TemplateField>
                            <asp:TemplateField HeaderText="Offer Letter">
                                <ItemTemplate>
                                    <asp:HyperLink ID="hlOfferLetter" runat="server" 
                                        NavigateUrl='<%# Eval("OfferLetterPath") %>' 
                                        Text="📄 View Offer Letter" 
                                        CssClass="offer-link" 
                                        Target="_blank" 
                                        Visible='<%# !string.IsNullOrEmpty(Eval("OfferLetterPath").ToString()) %>' />
                                    <asp:Label ID="lblNoOffer" runat="server" Text="—" 
                                        Visible='<%# string.IsNullOrEmpty(Eval("OfferLetterPath").ToString()) %>' />
                                </ItemTemplate>
                            </asp:TemplateField>
                        </Columns>
                    </asp:GridView>
                </div>
            </asp:Panel>
        </div>
    </div>
</asp:Content>