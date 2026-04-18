<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Dashboard.aspx.cs" Inherits="Placement_Automation.Dashboard" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">

<html xmlns="http://www.w3.org/1999/xhtml">
<head id="Head1" runat="server">
    <title>Placement Coordinator Dashboard</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <style type="text/css">
        /* Reset and base styles */
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }

        body {
            background: #f0f4f8;
            min-height: 100vh;
        }

        /* App Layout */
        .app-container {
            display: flex;
            min-height: 100vh;
        }

        /* Sidebar Styles - STATIC */
        .sidebar {
            width: 280px;
            background: linear-gradient(180deg, #1a2b4c 0%, #0f1a2f 100%);
            color: white;
            position: fixed;
            height: 100vh;
            overflow-y: auto;
            box-shadow: 4px 0 20px rgba(0,0,0,0.1);
            z-index: 1000;
            display: flex;
            flex-direction: column;
        }

        .sidebar-header {
            padding: 30px 20px;
            text-align: center;
            border-bottom: 1px solid rgba(255,255,255,0.1);
        }

        .sidebar-header h2 {
            font-size: 1.5em;
            margin-bottom: 5px;
            color: #fff;
        }

        .sidebar-header p {
            font-size: 0.9em;
            opacity: 0.7;
        }

        .coordinator-badge {
            background: rgba(255,255,255,0.1);
            padding: 15px;
            margin: 20px;
            border-radius: 12px;
            text-align: center;
            border: 1px solid rgba(255,255,255,0.1);
        }

        .coordinator-badge .name {
            font-size: 1.1em;
            font-weight: 600;
            display: block;
            margin-bottom: 5px;
        }

        .coordinator-badge .role {
            font-size: 0.85em;
            opacity: 0.7;
        }

        /* Quick Actions Menu */
        .quick-actions-menu {
            padding: 20px 15px;
            flex-grow: 1;
        }

        .menu-title {
            text-transform: uppercase;
            font-size: 0.8em;
            letter-spacing: 1px;
            opacity: 0.5;
            margin-bottom: 15px;
            padding-left: 10px;
        }

        .menu-item {
            display: flex;
            align-items: center;
            padding: 12px 15px;
            margin: 5px 0;
            border-radius: 12px;
            color: rgba(255,255,255,0.8);
            text-decoration: none;
            transition: all 0.3s ease;
            cursor: pointer;
            width: 100%;
            border: none;
            background: transparent;
            font-size: 1em;
            text-align: left;
        }

        .menu-item i {
            font-size: 1.3em;
            margin-right: 12px;
            width: 24px;
            text-align: center;
        }

        .menu-item:hover {
            background: rgba(255,255,255,0.1);
            color: white;
            transform: translateX(5px);
        }

        .menu-item.active {
            background: linear-gradient(90deg, #1976d2, #2196f3);
            color: white;
            box-shadow: 0 4px 15px rgba(25, 118, 210, 0.3);
        }

        .menu-divider {
            height: 1px;
            background: rgba(255,255,255,0.1);
            margin: 20px 0;
        }

        /* Logout button at bottom */
        .sidebar-footer {
            padding: 20px 15px;
            border-top: 1px solid rgba(255,255,255,0.1);
            margin-top: auto;
        }

        .logout-item {
            display: flex;
            align-items: center;
            padding: 12px 15px;
            margin: 5px 0;
            border-radius: 12px;
            color: #ff8a80;
            text-decoration: none;
            transition: all 0.3s ease;
            cursor: pointer;
            width: 100%;
            border: none;
            background: rgba(255, 138, 128, 0.1);
            font-size: 1em;
            text-align: left;
        }

        .logout-item i {
            font-size: 1.3em;
            margin-right: 12px;
            width: 24px;
            text-align: center;
        }

        .logout-item:hover {
            background: #ff8a80;
            color: #1a2b4c;
        }

        /* Main Content Area */
        .main-content {
            flex: 1;
            margin-left: 280px;
            padding: 30px;
            background: #f0f4f8;
        }

        /* Top Bar with Coordinator Name */
        .top-bar {
            background: white;
            border-radius: 16px;
            padding: 20px 30px;
            margin-bottom: 30px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            box-shadow: 0 2px 10px rgba(0,0,0,0.05);
        }

        .welcome-text h1 {
            font-size: 1.8em;
            color: #1e3c72;
            margin-bottom: 5px;
        }

        .welcome-text p {
            color: #666;
            font-size: 1em;
        }

        .date-badge {
            background: #f0f4f8;
            padding: 10px 25px;
            border-radius: 30px;
            color: #1976d2;
            font-weight: 500;
            font-size: 1.1em;
        }

        /* Dashboard Content */
        .dashboard-content {
            animation: fadeIn 0.5s ease;
        }

        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(20px); }
            to { opacity: 1; transform: translateY(0); }
        }

        /* Statistics Cards */
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 25px;
            margin-bottom: 30px;
        }

        .stat-card {
            background: white;
            border-radius: 20px;
            padding: 25px;
            box-shadow: 0 5px 20px rgba(0,0,0,0.05);
            transition: transform 0.3s ease;
            border: 1px solid #e0e7ff;
        }

        .stat-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 10px 30px rgba(0,0,0,0.1);
        }

        .stat-icon {
            width: 50px;
            height: 50px;
            background: linear-gradient(135deg, #1976d2, #64b5f6);
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-size: 1.5em;
            margin-bottom: 15px;
        }

        .stat-title {
            color: #666;
            font-size: 0.9em;
            text-transform: uppercase;
            letter-spacing: 1px;
            margin-bottom: 10px;
        }

        .stat-value {
            font-size: 2.2em;
            font-weight: 700;
            color: #1e3c72;
        }

        .stat-sub {
            display: flex;
            justify-content: space-between;
            color: #666;
            font-size: 0.9em;
            padding-top: 10px;
            margin-top: 10px;
            border-top: 2px solid #f0f4f8;
        }

        /* Gender Cards */
        .gender-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 25px;
            margin-bottom: 30px;
        }

        .gender-card {
            background: white;
            border-radius: 20px;
            padding: 25px;
            box-shadow: 0 5px 20px rgba(0,0,0,0.05);
        }

        .gender-header {
            display: flex;
            align-items: center;
            gap: 15px;
            margin-bottom: 20px;
        }

        .gender-icon {
            width: 50px;
            height: 50px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.5em;
        }

        .gender-icon.male {
            background: #e3f2fd;
            color: #1976d2;
        }

        .gender-icon.female {
            background: #fce4ec;
            color: #e91e63;
        }

        .gender-title {
            font-size: 1.2em;
            font-weight: 600;
            color: #1e3c72;
        }

        .gender-count {
            font-size: 1.8em;
            font-weight: 700;
            color: #1976d2;
            margin: 10px 0;
        }

        .progress-bar {
            height: 10px;
            background: #f0f4f8;
            border-radius: 10px;
            overflow: hidden;
            margin: 15px 0;
        }

        .progress-fill {
            height: 100%;
            background: linear-gradient(90deg, #1976d2, #64b5f6);
            border-radius: 10px;
            transition: width 0.3s ease;
        }

        /* Section Styles */
        .section {
            background: white;
            border-radius: 20px;
            padding: 25px;
            margin-bottom: 30px;
            box-shadow: 0 5px 20px rgba(0,0,0,0.05);
        }

        .section-title {
            font-size: 1.3rem;
            color: #1e3c72;
            margin-bottom: 20px;
            display: flex;
            align-items: center;
            gap: 10px;
            flex-wrap: wrap;
        }

        .section-title span {
            background: #1976d2;
            color: white;
            width: 35px;
            height: 35px;
            border-radius: 10px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
        }

        .year-filter {
            margin-left: auto;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .year-filter label {
            font-size: 0.9em;
            color: #666;
        }

        .year-dropdown {
            padding: 8px 15px;
            border: 1px solid #e0e7ff;
            border-radius: 8px;
            font-size: 0.9em;
            background: white;
            cursor: pointer;
            transition: all 0.3s ease;
        }

        .year-dropdown:hover {
            border-color: #1976d2;
        }

        .year-dropdown:focus {
            outline: none;
            border-color: #1976d2;
            box-shadow: 0 0 0 3px rgba(25, 118, 210, 0.1);
        }

        /* Year Cards */
        .year-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 20px;
            margin-bottom: 30px;
        }

        .year-card {
            background: linear-gradient(135deg, #f5f9ff 0%, #e3f2fd 100%);
            border-radius: 15px;
            padding: 20px;
            border: 1px solid #e0e7ff;
            transition: transform 0.3s ease, box-shadow 0.3s ease;
        }

        .year-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 10px 25px rgba(0,0,0,0.1);
        }

        .year-card .year {
            font-size: 1.2em;
            font-weight: 600;
            color: #1976d2;
            margin-bottom: 10px;
        }

        .year-card .total {
            font-size: 1.8em;
            font-weight: 700;
            color: #1e3c72;
        }

        /* GridView Styles */
        .grid-container {
            overflow-x: auto;
            border-radius: 12px;
            border: 1px solid #e0e7ff;
        }

        .gridview {
            width: 100%;
            border-collapse: collapse;
            background: white;
        }

        .gridview th {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
            padding: 15px;
            font-weight: 600;
            text-align: left;
        }

        .gridview td {
            padding: 12px 15px;
            border-bottom: 1px solid #e0e7ff;
        }

        .gridview tr:hover {
            background: #f5f9ff;
        }

        .gridview tr:last-child td {
            border-bottom: none;
        }

        /* Message Panel */
        .message-panel {
            padding: 15px 20px;
            border-radius: 12px;
            margin-bottom: 20px;
            animation: slideIn 0.3s ease;
        }

        @keyframes slideIn {
            from { opacity: 0; transform: translateY(-10px); }
            to { opacity: 1; transform: translateY(0); }
        }

        .message-success {
            background: #d4edda;
            color: #155724;
            border-left: 4px solid #28a745;
        }

        .message-error {
            background: #f8d7da;
            color: #721c24;
            border-left: 4px solid #dc3545;
        }

        /* Responsive Design */
        @media screen and (max-width: 1200px) {
            .stats-grid {
                grid-template-columns: repeat(2, 1fr);
            }
        }

        @media screen and (max-width: 992px) {
            .sidebar {
                width: 80px;
            }
            
            .sidebar-header h2, .sidebar-header p, .coordinator-badge, .menu-item span, .menu-title, .logout-item span {
                display: none;
            }
            
            .menu-item, .logout-item {
                justify-content: center;
                padding: 15px;
            }
            
            .menu-item i, .logout-item i {
                margin-right: 0;
                font-size: 1.5em;
            }
            
            .main-content {
                margin-left: 80px;
            }
            
            .gender-grid {
                grid-template-columns: 1fr;
            }
        }

        @media screen and (max-width: 768px) {
            .main-content {
                padding: 15px;
            }
            
            .stats-grid {
                grid-template-columns: 1fr;
            }
            
            .top-bar {
                flex-direction: column;
                gap: 15px;
                text-align: center;
            }
            
            .section-title {
                flex-direction: column;
                align-items: flex-start;
            }
            
            .year-filter {
                margin-left: 0;
                margin-top: 10px;
            }
        }

        /* Loading Animation */
        .loading {
            display: inline-block;
            width: 20px;
            height: 20px;
            border: 3px solid #f3f3f3;
            border-top: 3px solid #1976d2;
            border-radius: 50%;
            animation: spin 1s linear infinite;
        }

        @keyframes spin {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(360deg); }
        }

        /* Custom Scrollbar */
        ::-webkit-scrollbar {
            width: 8px;
            height: 8px;
        }

        ::-webkit-scrollbar-track {
            background: #f1f1f1;
        }

        ::-webkit-scrollbar-thumb {
            background: #888;
            border-radius: 4px;
        }

        ::-webkit-scrollbar-thumb:hover {
            background: #555;
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div class="app-container">
            <!-- STATIC SIDEBAR - Same across all pages -->
            <div class="sidebar">
                <div class="sidebar-header">
                    <h2>🎓 Placement</h2>
                    <p>Coordinator Portal</p>
                </div>
                
                <div class="coordinator-badge">
                    <span class="name"><asp:Label ID="lblSidebarName" runat="server" Text="Coordinator" /></span>
                    <span class="role">Placement Coordinator</span>
                </div>

                <div class="quick-actions-menu">
                    <div class="menu-title">Quick Actions</div>
                    
                    <asp:Button ID="btnSidebarAddUser" runat="server" 
                        CssClass="menu-item"
                        Text="👥 Users" onclick="btnSidebarAddUser_Click" />
                    
                    <asp:Button ID="btnSidebarTraining" runat="server" 
                        CssClass="menu-item" 
                        OnClick="btnTraining_Click"
                        Text="📝 Training" />
                        
                    <asp:Button ID="btnSidebarAddCompany" runat="server" 
                        CssClass="menu-item" 
                        OnClick="btnAddCompany_Click"
                        Text="🏢 Company" />
                        
                    <asp:Button ID="btnSidebarAddDrive" runat="server" 
                        CssClass="menu-item" 
                        OnClick="btnAddDrive_Click"
                        Text="➕ Drives" />
                    
                    <asp:Button ID="btnSidebarManageOffers" runat="server" 
                        CssClass="menu-item" 
                        OnClick="btnManageOffers_Click"
                        Text="🎯 Offers" />
                        
                    <asp:Button ID="btnSidebarReports" runat="server" 
                        CssClass="menu-item" 
                        OnClick="btnReports_Click"
                        Text="📊 Reports" />
                </div>

                <!-- Logout at Bottom -->
                <div class="sidebar-footer">
                    <asp:Button ID="btnLogout" runat="server" 
                        CssClass="logout-item" 
                        OnClick="btnLogout_Click"
                        Text="🚪 Logout" />
                </div>
            </div>

            <!-- Main Content Area -->
            <div class="main-content">
                <!-- Top Bar with Coordinator Name and Date -->
                <div class="top-bar">
                    <div class="welcome-text">
                        <h1>Welcome, <asp:Label ID="lblCoordinatorName" runat="server" />!</h1>
                        <p>Placement Coordinator Dashboard</p>
                    </div>
                    <div class="date-badge">
                        <asp:Label ID="lblCurrentDate" runat="server" />
                    </div>
                </div>

                <!-- Dynamic Dashboard Content -->
                <div class="dashboard-content">
                    <!-- Message Panel -->
                    <asp:Panel ID="pnlMessage" runat="server" Visible="false" 
                        CssClass="message-panel">
                        <asp:Label ID="lblMessage" runat="server" />
                    </asp:Panel>

                    <!-- Statistics Grid -->
                    <div class="stats-grid">
                        <div class="stat-card">
                            <div class="stat-icon">👥</div>
                            <div class="stat-title">Total Students</div>
                            <div class="stat-value"><asp:Label ID="lblTotalStudents" runat="server" Text="0" /></div>
                        </div>

                        <div class="stat-card">
                            <div class="stat-icon">✅</div>
                            <div class="stat-title">Total Placed</div>
                            <div class="stat-value"><asp:Label ID="lblTotalPlaced" runat="server" Text="0" /></div>
                            <div class="stat-sub">
                                <span>Rate: <asp:Label ID="lblPlacementRate" runat="server" Text="0%" /></span>
                            </div>
                        </div>

                        <div class="stat-card">
                            <div class="stat-icon">🏢</div>
                            <div class="stat-title">Companies</div>
                            <div class="stat-value"><asp:Label ID="lblTotalCompanies" runat="server" Text="0" /></div>
                        </div>

                        <div class="stat-card">
                            <div class="stat-icon">📋</div>
                            <div class="stat-title">Active Drives</div>
                            <div class="stat-value"><asp:Label ID="lblActiveDrives" runat="server" Text="0" /></div>
                        </div>
                    </div>

                    <!-- Gender Statistics -->
                    <div class="gender-grid">
                        <div class="gender-card">
                            <div class="gender-header">
                                <div class="gender-icon male">👨</div>
                                <div class="gender-title">Male Students</div>
                            </div>
                            <div class="gender-count"><asp:Label ID="lblMaleCount" runat="server" Text="0" /></div>
                            <div class="progress-bar">
                                <div class="progress-fill" id="progressMale" runat="server" style="width: 0%"></div>
                            </div>
                            <div style="display: flex; justify-content: space-between;">
                                <span>Placed: <asp:Label ID="lblMalePlaced" runat="server" Text="0" /></span>
                                <span><asp:Label ID="lblMaleRate" runat="server" Text="0%" /></span>
                            </div>
                        </div>

                        <div class="gender-card">
                            <div class="gender-header">
                                <div class="gender-icon female">👩</div>
                                <div class="gender-title">Female Students</div>
                            </div>
                            <div class="gender-count"><asp:Label ID="lblFemaleCount" runat="server" Text="0" /></div>
                            <div class="progress-bar">
                                <div class="progress-fill" id="progressFemale" runat="server" style="width: 0%"></div>
                            </div>
                            <div style="display: flex; justify-content: space-between;">
                                <span>Placed: <asp:Label ID="lblFemalePlaced" runat="server" Text="0" /></span>
                                <span><asp:Label ID="lblFemaleRate" runat="server" Text="0%" /></span>
                            </div>
                        </div>
                    </div>

                    <!-- Year-wise Statistics with Dynamic Filter -->
                    <div class="section">
                        <h3 class="section-title">
                            <span>📅</span> 
                            Year-wise Placement Statistics
                            <div class="year-filter">
                                <label>Show years:</label>
                                <asp:DropDownList ID="ddlYearRange" runat="server" AutoPostBack="true" 
    OnSelectedIndexChanged="ddlYearRange_SelectedIndexChanged" 
    CssClass="year-dropdown">
    <asp:ListItem Text="2023-2026 (Last 4 Years)" Value="4" Selected="True" />
    <asp:ListItem Text="2024-2026 (Last 3 Years)" Value="3" />
    <asp:ListItem Text="2025-2026 (Last 2 Years)" Value="2" />
    <asp:ListItem Text="2026 Only" Value="1" />
    <asp:ListItem Text="All Available Years" Value="all" />
    <asp:ListItem Text="Custom Range" Value="custom" />
</asp:DropDownList>
                            </div>
                        </h3>
                        
                        <!-- Dynamic Year Cards Container -->
                        <asp:PlaceHolder ID="phYearCards" runat="server"></asp:PlaceHolder>
                    </div>

                    <!-- Department Statistics -->
                    <div class="section">
                        <h3 class="section-title"><span>🏛️</span> Department-wise Statistics</h3>
                        <div class="grid-container">
                            <asp:GridView ID="gvDeptStats" runat="server" CssClass="gridview" 
                                AutoGenerateColumns="true" GridLines="None" 
                                EmptyDataText="No department statistics available"
                                ShowHeaderWhenEmpty="true" />
                        </div>
                    </div>

                    <!-- Recent Placements -->
                    <div class="section">
                        <h3 class="section-title"><span>🕒</span> Recent Placements</h3>
                        <div class="grid-container">
                            <asp:GridView ID="gvRecentPlacements" runat="server" CssClass="gridview" 
                                AutoGenerateColumns="true" GridLines="None" 
                                EmptyDataText="No recent placements"
                                ShowHeaderWhenEmpty="true" />
                        </div>
                    </div>

                    <asp:HiddenField ID="hfSelectedYear" runat="server" Value="2026" />
                </div>
            </div>
        </div>

        <script type="text/javascript">
            // Highlight active menu item
            function setActiveMenuItem() {
                var menuItems = document.querySelectorAll('.menu-item');
                for (var i = 0; i < menuItems.length; i++) {
                    menuItems[i].addEventListener('click', function() {
                        for (var j = 0; j < menuItems.length; j++) {
                            menuItems[j].classList.remove('active');
                        }
                        this.classList.add('active');
                    });
                }
            }

            // Auto-hide message panel after 5 seconds
            function setupMessageAutoHide() {
                var messagePanel = document.getElementById('pnlMessage');
                if (messagePanel && messagePanel.style.display !== 'none') {
                    setTimeout(function() {
                        messagePanel.style.display = 'none';
                    }, 5000);
                }
            }

            window.onload = function() {
                setActiveMenuItem();
                setupMessageAutoHide();
            };
        </script>
    </form>
</body>
</html>