<%@ Page Title="Placement Reports" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Reports.aspx.cs" Inherits="Placement_Automation.Reports" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        /* Reports page specific styles */
        .reports-body {
            padding: 20px;
        }

        /* Header Styles */
        .header {
            background: white;
            border-radius: 16px;
            padding: 20px 30px;
            margin-bottom: 30px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 15px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.05);
        }

        .header-left h2 {
            font-size: 1.8em;
            color: #1e3c72;
            margin-bottom: 5px;
        }

        .header-left p {
            color: #666;
            font-size: 1em;
        }

        .btn-back {
            background: #6c757d;
            color: white;
            border: none;
            padding: 10px 25px;
            border-radius: 8px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
        }

        .btn-back:hover {
            background: #5a6268;
            transform: translateY(-2px);
        }

        /* Filter Section */
        .filter-section {
            background: linear-gradient(135deg, #f5f9ff 0%, #e3f2fd 100%);
            border-radius: 20px;
            padding: 25px;
            margin-bottom: 30px;
            border: 2px solid #e0e7ff;
        }

        .filter-title {
            font-size: 1.3em;
            color: #1e3c72;
            margin-bottom: 20px;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .filter-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 20px;
            margin-bottom: 20px;
        }

        .filter-group {
            display: flex;
            flex-direction: column;
        }

        .filter-group label {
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

        .filter-actions {
            display: flex;
            gap: 15px;
            justify-content: flex-end;
            flex-wrap: wrap;
        }

        .btn-apply {
            background: linear-gradient(135deg, #28a745 0%, #20c997 100%);
            color: white;
            border: none;
            padding: 12px 30px;
            border-radius: 30px;
            font-size: 1em;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            box-shadow: 0 4px 15px rgba(40, 167, 69, 0.3);
        }

        .btn-apply:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(40, 167, 69, 0.4);
        }

        .btn-reset {
            background: white;
            color: #1976d2;
            border: 2px solid #1976d2;
            padding: 12px 30px;
            border-radius: 30px;
            font-size: 1em;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
        }

        .btn-reset:hover {
            background: #e3f2fd;
            transform: translateY(-2px);
        }

        .btn-export {
            background: linear-gradient(135deg, #ffc107 0%, #fd7e14 100%);
            color: white;
            border: none;
            padding: 12px 30px;
            border-radius: 30px;
            font-size: 1em;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            box-shadow: 0 4px 15px rgba(255, 193, 7, 0.3);
        }

        .btn-export:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(255, 193, 7, 0.4);
        }

        /* Summary Cards */
        .summary-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 25px;
            margin-bottom: 30px;
        }

        .summary-card {
            background: white;
            border-radius: 15px;
            padding: 25px;
            box-shadow: 0 5px 15px rgba(0,0,0,0.05);
            border: 2px solid #e0e7ff;
            position: relative;
            overflow: hidden;
        }

        .summary-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 4px;
            background: linear-gradient(90deg, #1976d2, #64b5f6);
        }

        .summary-label {
            color: #666;
            font-size: 0.9em;
            text-transform: uppercase;
            margin-bottom: 10px;
        }

        .summary-value {
            font-size: 2.2em;
            font-weight: 700;
            color: #1e3c72;
        }

        .summary-sub {
            color: #28a745;
            font-size: 0.9em;
            margin-top: 5px;
        }

        /* Report Tabs */
        .report-tabs {
            display: flex;
            gap: 10px;
            margin-bottom: 25px;
            flex-wrap: wrap;
            border-bottom: 2px solid #e0e7ff;
            padding-bottom: 15px;
        }

        .tab-btn {
            padding: 12px 25px;
            border: none;
            border-radius: 30px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            background: white;
            color: #1e3c72;
            border: 2px solid #e0e7ff;
        }

        .tab-btn:hover {
            border-color: #1976d2;
            background: #e3f2fd;
        }

        .tab-btn.active {
            background: #1976d2;
            color: white;
            border-color: #1976d2;
        }

        /* Report Sections */
        .report-section {
            background: white;
            border-radius: 15px;
            padding: 25px;
            margin-bottom: 30px;
            border: 2px solid #e0e7ff;
        }

        .section-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 20px;
            flex-wrap: wrap;
            gap: 15px;
        }

        .section-header h3 {
            font-size: 1.4em;
            color: #1e3c72;
            display: flex;
            align-items: center;
            gap: 10px;
            margin: 0;
        }

        /* Grid Container */
        .grid-container {
            overflow-x: auto;
            border-radius: 12px;
            border: 2px solid #e0e7ff;
        }

        .gridview {
            width: 100%;
            border-collapse: collapse;
            background: white;
        }

        .gridview th {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
            padding: 12px 15px;
            font-weight: 600;
            text-align: left;
        }

        .gridview td {
            padding: 10px 15px;
            border-bottom: 1px solid #e0e7ff;
        }

        .gridview tr:hover {
            background: #f5f9ff;
        }

        .gridview tr:last-child td {
            border-bottom: none;
        }

        /* Export Options */
        .export-options {
            display: flex;
            gap: 10px;
        }

        .btn-excel {
            background: #28a745;
            color: white;
            border: none;
            padding: 8px 20px;
            border-radius: 8px;
            cursor: pointer;
            font-weight: 600;
            transition: all 0.3s ease;
        }

        .btn-excel:hover {
            background: #218838;
            transform: translateY(-2px);
        }

        

        /* Stats Mini Cards */
        .stats-mini-grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 15px;
            margin-top: 20px;
        }

        .stat-mini-card {
            background: #f8f9fa;
            border-radius: 10px;
            padding: 15px;
            text-align: center;
            border: 1px solid #e0e7ff;
        }

        .stat-mini-value {
            font-size: 1.8em;
            font-weight: 700;
            color: #1976d2;
        }

        .stat-mini-label {
            color: #666;
            font-size: 0.9em;
        }

        /* Message Panel */
        .message-panel {
            padding: 15px;
            border-radius: 8px;
            margin-bottom: 20px;
            text-align: center;
        }

        .message-success {
            background: #d4edda;
            color: #155724;
            border-left: 6px solid #28a745;
        }

        .message-error {
            background: #f8d7da;
            color: #721c24;
            border-left: 6px solid #dc3545;
        }

        /* Responsive */
        @media screen and (max-width: 1024px) {
            .summary-grid {
                grid-template-columns: repeat(2, 1fr);
            }
            
            .stats-mini-grid {
                grid-template-columns: repeat(2, 1fr);
            }
        }

        @media screen and (max-width: 768px) {
            .header {
                flex-direction: column;
                text-align: center;
            }
            
            .filter-grid {
                grid-template-columns: 1fr;
            }
            
            .summary-grid {
                grid-template-columns: 1fr;
            }
            
            .stats-mini-grid {
                grid-template-columns: 1fr;
            }
            
            .filter-actions {
                flex-direction: column;
            }
            
            .btn-apply, .btn-reset, .btn-export {
                width: 100%;
            }
            
            .section-header {
                flex-direction: column;
                text-align: center;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="reports-body">
        <!-- Header -->
        <div class="header">
            <div class="header-left">
                <h2>📊 Placement Reports</h2>
                <p>Comprehensive analytics and insights</p>
            </div>
            <asp:Button ID="btnBack" runat="server" Text="← Back to Dashboard" 
                CssClass="btn-back" OnClick="btnBack_Click" />
        </div>

        <!-- Message Panel -->
        <asp:Panel ID="pnlMessage" runat="server" Visible="false" CssClass="message-panel">
            <asp:Label ID="lblMessage" runat="server" />
        </asp:Panel>

        <!-- Summary Cards -->
        <div class="summary-grid">
            <div class="summary-card">
                <div class="summary-label">Total Students</div>
                <div class="summary-value"><asp:Label ID="lblTotalStudents" runat="server" Text="0" /></div>
                <div class="summary-sub">Across all departments</div>
            </div>
            <div class="summary-card">
                <div class="summary-label">Total Placed</div>
                <div class="summary-value"><asp:Label ID="lblTotalPlaced" runat="server" Text="0" /></div>
                <div class="summary-sub"><asp:Label ID="lblPlacementRate" runat="server" Text="0%" /> placement rate</div>
            </div>
            <div class="summary-card">
                <div class="summary-label">Avg Package</div>
                <div class="summary-value"><asp:Label ID="lblAvgPackage" runat="server" Text="0 LPA" /></div>
                <div class="summary-sub">Highest: <asp:Label ID="lblHighestPackage" runat="server" Text="0 LPA" /></div>
            </div>
            <div class="summary-card">
                <div class="summary-label">Total Offers</div>
                <div class="summary-value"><asp:Label ID="lblTotalOffers" runat="server" Text="0" /></div>
                <div class="summary-sub"><asp:Label ID="lblMultiOffers" runat="server" Text="0" /> students with multiple offers</div>
            </div>
        </div>

        <!-- Report Tabs -->
        <div class="report-tabs">
            <asp:Button ID="btnDeptReport" runat="server" Text="🏛️ Department Report" 
                CssClass="tab-btn active" CommandName="Dept" OnClick="Tab_Click" />
            <asp:Button ID="btnYearReport" runat="server" Text="📅 Yearly Report" 
                CssClass="tab-btn" CommandName="Year" OnClick="Tab_Click" />
            <asp:Button ID="btnCompanyReport" runat="server" Text="🏢 Company Report" 
                CssClass="tab-btn" CommandName="Company" OnClick="Tab_Click" />
            <asp:Button ID="btnStudentReport" runat="server" Text="👥 Student Report" 
                CssClass="tab-btn" CommandName="Student" OnClick="Tab_Click" />
            <asp:Button ID="btnDriveReport" runat="server" Text="🚗 Drive Report" 
                CssClass="tab-btn" CommandName="Drive" OnClick="Tab_Click" />
        </div>

        <!-- Department Report Section -->
        <asp:Panel ID="pnlDeptReport" runat="server" CssClass="report-section" Visible="true">
            <div class="section-header">
                <h3>🏛️ Department-wise Placement Report</h3>
                <div class="export-options">
                    <asp:Button ID="btnExportDept" runat="server" Text="Excel" CssClass="btn-excel" OnClick="btnExportDept_Click" />
                    
                </div>
            </div>
            <div class="grid-container">
                <asp:GridView ID="gvDeptReport" runat="server" CssClass="gridview" 
                    AutoGenerateColumns="False" GridLines="None" Width="100%"
                    EmptyDataText="No department data available">
                    <Columns>
                        <asp:BoundField DataField="Department" HeaderText="Department" />
                        <asp:BoundField DataField="TotalStudents" HeaderText="Total Students" />
                        <asp:BoundField DataField="Placed" HeaderText="Placed" />
                        <asp:BoundField DataField="PlacementRate" HeaderText="Placement Rate" DataFormatString="{0:F1}%" />
                        <asp:BoundField DataField="AvgPackage" HeaderText="Avg Package" DataFormatString="{0:F2} LPA" />
                        <asp:BoundField DataField="MaxPackage" HeaderText="Max Package" DataFormatString="{0:F2} LPA" />
                        <asp:BoundField DataField="TotalOffers" HeaderText="Total Offers" />
                    </Columns>
                </asp:GridView>
            </div>
        </asp:Panel>

        <!-- Yearly Report Section -->
        <asp:Panel ID="pnlYearReport" runat="server" CssClass="report-section" Visible="false">
            <div class="section-header">
                <h3>📅 Year-wise Placement Report</h3>
                <div class="export-options">
                    <asp:Button ID="btnExportYear" runat="server" Text="Excel" CssClass="btn-excel" OnClick="btnExportYear_Click" />
                    
                </div>
            </div>
            <div class="grid-container">
                <asp:GridView ID="gvYearReport" runat="server" CssClass="gridview" 
    AutoGenerateColumns="False" GridLines="None" Width="100%"
    EmptyDataText="No yearly data available">
    <Columns>
        <asp:BoundField DataField="Year" HeaderText="Year" />
        <asp:BoundField DataField="TotalStudents" HeaderText="Total Students" />
        <asp:BoundField DataField="Placed" HeaderText="Placed" />
        <asp:BoundField DataField="PlacementRate" HeaderText="Placement Rate" DataFormatString="{0:F1}%" />
        <asp:BoundField DataField="AvgPackage" HeaderText="Avg Package" DataFormatString="{0:F2} LPA" />
        <asp:BoundField DataField="MaxPackage" HeaderText="Max Package" DataFormatString="{0:F2} LPA" />
        <asp:BoundField DataField="CompaniesVisited" HeaderText="Companies Visited" />
        <asp:BoundField DataField="StudentsWith1Offer" HeaderText="1 Offer" />
        <asp:BoundField DataField="StudentsWith2Offers" HeaderText="2 Offers" />
        <asp:BoundField DataField="StudentsWith3Offers" HeaderText="3 Offers" />
        <asp:BoundField DataField="StudentsWith4PlusOffers" HeaderText="4+ Offers" />
    </Columns>
</asp:GridView>
            </div>
            
            <div class="stats-mini-grid">
                <div class="stat-mini-card">
                    <div class="stat-mini-value"><asp:Label ID="lblBestYear" runat="server" Text="2026" /></div>
                    <div class="stat-mini-label">Best Performing Year</div>
                </div>
                <div class="stat-mini-card">
                    <div class="stat-mini-value"><asp:Label ID="lblYearGrowth" runat="server" Text="+15%" /></div>
                    <div class="stat-mini-label">Year-over-Year Growth</div>
                </div>
                <div class="stat-mini-card">
                    <div class="stat-mini-value"><asp:Label ID="lblYearAvg" runat="server" Text="8.5 LPA" /></div>
                    <div class="stat-mini-label">Average Package Trend</div>
                </div>
            </div>
        </asp:Panel>

        <!-- Company Report Section -->
        <asp:Panel ID="pnlCompanyReport" runat="server" CssClass="report-section" Visible="false">
            <div class="section-header">
                <h3>🏢 Company-wise Placement Report</h3>
                <div class="export-options">
                    <asp:Button ID="btnExportCompany" runat="server" Text="Excel" CssClass="btn-excel" OnClick="btnExportCompany_Click" />
                    
                </div>
            </div>
            <div class="grid-container">
                <asp:GridView ID="gvCompanyReport" runat="server" CssClass="gridview" 
                    AutoGenerateColumns="False" GridLines="None" Width="100%"
                    EmptyDataText="No company data available">
                    <Columns>
                        <asp:BoundField DataField="CompanyName" HeaderText="Company" />
                        <asp:BoundField DataField="Sector" HeaderText="Sector" />
                        <asp:BoundField DataField="StudentsHired" HeaderText="Students Hired" />
                        <asp:BoundField DataField="AvgPackage" HeaderText="Avg Package" DataFormatString="{0:F2} LPA" />
                        <asp:BoundField DataField="MaxPackage" HeaderText="Max Package" DataFormatString="{0:F2} LPA" />
                        <asp:BoundField DataField="DriveDate" HeaderText="Drive Date" DataFormatString="{0:dd-MMM-yyyy}" />
                    </Columns>
                </asp:GridView>
            </div>
            
            <div class="stats-mini-grid">
                <div class="stat-mini-card">
                    <div class="stat-mini-value"><asp:Label ID="lblTopRecruiter" runat="server" Text="Microsoft" /></div>
                    <div class="stat-mini-label">Top Recruiter</div>
                </div>
                <div class="stat-mini-card">
                    <div class="stat-mini-value"><asp:Label ID="lblTopPackage" runat="server" Text="45 LPA" /></div>
                    <div class="stat-mini-label">Highest Package</div>
                </div>
                <div class="stat-mini-card">
                    <div class="stat-mini-value"><asp:Label ID="lblTotalCompanies" runat="server" Text="25" /></div>
                    <div class="stat-mini-label">Companies Visited</div>
                </div>
            </div>
        </asp:Panel>

        <!-- Student Report Section -->
        <asp:Panel ID="pnlStudentReport" runat="server" CssClass="report-section" Visible="false">
            <div class="section-header">
                <h3>👥 Top Performing Students</h3>
                <div class="export-options">
                    <asp:Button ID="btnExportStudent" runat="server" Text="Excel" CssClass="btn-excel" OnClick="btnExportStudent_Click" />
                    
                </div>
            </div>
            <div class="grid-container">
                <asp:GridView ID="gvStudentReport" runat="server" CssClass="gridview" 
                    AutoGenerateColumns="False" GridLines="None" Width="100%"
                    EmptyDataText="No student data available">
                    <Columns>
                        <asp:BoundField DataField="FullName" HeaderText="Student Name" />
                        <asp:BoundField DataField="RegisterNo" HeaderText="Register No" />
                        <asp:BoundField DataField="Department" HeaderText="Department" />
                        <asp:BoundField DataField="Companies" HeaderText="Companies" />
                        <asp:BoundField DataField="TotalOffers" HeaderText="Total Offers" />
                        <asp:BoundField DataField="HighestPackage" HeaderText="Highest Package" DataFormatString="{0:F2} LPA" />
                        <asp:BoundField DataField="TotalPackages" HeaderText="Total Package Value" DataFormatString="{0:F2} LPA" />
                    </Columns>
                </asp:GridView>
            </div>
        </asp:Panel>

        <!-- Drive Report Section -->
        <asp:Panel ID="pnlDriveReport" runat="server" CssClass="report-section" Visible="false">
            <div class="section-header">
                <h3>🚗 Drive Performance Report</h3>
                <div class="export-options">
                    <asp:Button ID="btnExportDrive" runat="server" Text="Excel" CssClass="btn-excel" OnClick="btnExportDrive_Click" />
                   
                </div>
            </div>
            <div class="grid-container">
                <asp:GridView ID="gvDriveReport" runat="server" CssClass="gridview" 
                    AutoGenerateColumns="False" GridLines="None" Width="100%"
                    EmptyDataText="No drive data available">
                    <Columns>
                        <asp:BoundField DataField="CompanyName" HeaderText="Company" />
                        <asp:BoundField DataField="DriveDate" HeaderText="Drive Date" DataFormatString="{0:dd-MMM-yyyy}" />
                        <asp:BoundField DataField="Location" HeaderText="Location" />
                        <asp:BoundField DataField="Course" HeaderText="Course" />
                        <asp:BoundField DataField="Applied" HeaderText="Applied" />
                        <asp:BoundField DataField="Selected" HeaderText="Selected" />
                        <asp:BoundField DataField="Package" HeaderText="Package (LPA)" DataFormatString="{0:F2}" />
                        <asp:BoundField DataField="SelectionRate" HeaderText="Selection Rate" DataFormatString="{0:F1}%" />
                    </Columns>
                </asp:GridView>
            </div>
        </asp:Panel>
    </div>
</asp:Content>