<%@ Page Title="Student Dashboard" Language="C#" MasterPageFile="~/Student.Master" AutoEventWireup="true" CodeBehind="StudentDashboard.aspx.cs" Inherits="Placement_Automation.StudentDashboard" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style type="text/css">
        .dashboard-container {
            max-width: 1200px;
            margin: 0 auto;
            padding: 20px;
        }

        .welcome-card {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
            padding: 30px;
            border-radius: 20px;
            margin-bottom: 30px;
            text-align: center;
        }

        .welcome-card h2 {
            font-size: 2em;
            margin-bottom: 10px;
        }

        .welcome-card p {
            font-size: 1.1em;
            opacity: 0.9;
        }

        /* Stats Section */
        .stats-section {
            background: #f8fafc;
            border-radius: 20px;
            padding: 20px;
            margin-bottom: 30px;
        }

        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 20px;
            margin-top: 15px;
        }

        .stat-item {
            background: white;
            padding: 20px;
            border-radius: 15px;
            text-align: center;
            border: 1px solid #e0e7ff;
            transition: transform 0.3s ease;
        }

        .stat-item:hover {
            transform: translateY(-5px);
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.1);
        }

        .stat-value {
            font-size: 2.5em;
            font-weight: 700;
            color: #1976d2;
        }

        .stat-label {
            color: #666;
            margin-top: 5px;
            font-size: 0.9em;
        }

        /* Charts Section */
        .charts-section {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(450px, 1fr));
            gap: 30px;
            margin-bottom: 30px;
        }

        .chart-card {
            background: white;
            border-radius: 20px;
            padding: 20px;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.1);
            border: 1px solid #e0e7ff;
        }

        .chart-card h3 {
            color: #1e3c72;
            font-size: 1.2em;
            margin-bottom: 20px;
            padding-bottom: 10px;
            border-bottom: 2px solid #e0e7ff;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .chart-container {
            position: relative;
            height: 300px;
            margin: 20px 0;
        }

        canvas {
            max-height: 250px;
            width: 100% !important;
        }

        /* Recent Drives Section */
        .recent-section {
            background: white;
            border-radius: 20px;
            padding: 20px;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.1);
            border: 1px solid #e0e7ff;
        }

        .recent-section h3 {
            color: #1e3c72;
            font-size: 1.2em;
            margin-bottom: 20px;
            padding-bottom: 10px;
            border-bottom: 2px solid #e0e7ff;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .table-container {
            overflow-x: auto;
            border-radius: 12px;
        }

        .drive-table {
            width: 100%;
            border-collapse: collapse;
        }

        .drive-table th {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
            padding: 12px;
            font-weight: 600;
            text-align: left;
        }

        .drive-table td {
            padding: 10px;
            border-bottom: 1px solid #e0e7ff;
        }

        .drive-table tr:hover {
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
        }

        .status-selected {
            background: #17a2b8;
            color: white;
        }

        .status-pending {
            background: #ffc107;
            color: #856404;
        }

        .status-rejected {
            background: #dc3545;
            color: white;
        }

        .grid-pager {
            padding: 15px;
            text-align: center;
            background: #f5f9ff;
            border-top: 1px solid #e0e7ff;
        }

        @media screen and (max-width: 768px) {
            .dashboard-container {
                padding: 10px;
            }
            .charts-section {
                grid-template-columns: 1fr;
            }
            .stats-grid {
                grid-template-columns: repeat(2, 1fr);
            }
            .chart-container {
                height: 250px;
            }
        }

        @media screen and (max-width: 480px) {
            .stats-grid {
                grid-template-columns: 1fr;
            }
        }
    </style>
    <!-- Chart.js CDN -->
    <script src="https://cdn.jsdelivr.net/npm/chart.js@3.9.1/dist/chart.min.js"></script>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="dashboard-container">
        <div class="welcome-card">
            <h2>Welcome, <asp:Label ID="lblStudentName" runat="server" />!</h2>
            <p>Placement Automation System - Student Portal</p>
        </div>

        <!-- Statistics Section -->
        <div class="stats-section">
            <h3 style="color: #1e3c72; margin-bottom: 15px;">📊 Your Placement Statistics</h3>
            <div class="stats-grid">
                <div class="stat-item">
                    <div class="stat-value"><asp:Label ID="lblApplicationsCount" runat="server" Text="0" /></div>
                    <div class="stat-label">Total Applications</div>
                </div>
                <div class="stat-item">
                    <div class="stat-value"><asp:Label ID="lblShortlistedCount" runat="server" Text="0" /></div>
                    <div class="stat-label">Shortlisted</div>
                </div>
                <div class="stat-item">
                    <div class="stat-value"><asp:Label ID="lblSelectedCount" runat="server" Text="0" /></div>
                    <div class="stat-label">Selected</div>
                </div>
                <div class="stat-item">
                    <div class="stat-value"><asp:Label ID="lblPlacedCount" runat="server" Text="0" /></div>
                    <div class="stat-label">Placed</div>
                </div>
            </div>
        </div>

        <!-- Charts Section -->
        <div class="charts-section">
            <!-- Application Status Chart -->
            <div class="chart-card">
                <h3><i>📈</i> Application Status</h3>
                <div class="chart-container">
                    <canvas id="statusChart"></canvas>
                </div>
            </div>

            <!-- Round-wise Performance Chart -->
            <div class="chart-card">
                <h3><i>🔄</i> Round-wise Performance</h3>
                <div class="chart-container">
                    <canvas id="roundsChart"></canvas>
                </div>
            </div>
        </div>

        <!-- Recent Drives Section -->
        <div class="recent-section">
            <h3><i>📋</i> Recent Drives & Application Status</h3>
            <div class="table-container">
                <asp:GridView ID="gvDrives" runat="server" CssClass="drive-table" AutoGenerateColumns="False" 
                    AllowPaging="True" PageSize="5" OnPageIndexChanging="gvDrives_PageIndexChanging"
                    EmptyDataText="No applications found.">
                    <Columns>
                        <asp:BoundField DataField="Company_Name" HeaderText="Company" />
                        <asp:BoundField DataField="Date" HeaderText="Drive Date" />
                        <asp:BoundField DataField="Location" HeaderText="Location" />
                        <asp:BoundField DataField="Package" HeaderText="Package (LPA)" DataFormatString="{0:F2}" />
                        <asp:TemplateField HeaderText="Status">
                            <ItemTemplate>
                                <asp:Label ID="lblStatus" runat="server" 
                                    Text='<%# Eval("Status") %>' 
                                    CssClass='<%# GetStatusClass(Eval("Status").ToString()) %>' />
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                    <PagerStyle CssClass="grid-pager" />
                </asp:GridView>
            </div>
        </div>
    </div>

    <asp:HiddenField ID="hfStatusData" runat="server" />
    <asp:HiddenField ID="hfRoundsData" runat="server" />
    <asp:HiddenField ID="hfRoundsLabels" runat="server" />

    <script type="text/javascript">
        let statusChart = null;
        let roundsChart = null;

        function loadCharts() {
            // Application Status Chart Data
            const applicationsCount = parseInt(document.getElementById('<%= lblApplicationsCount.ClientID %>').innerText) || 0;
            const shortlistedCount = parseInt(document.getElementById('<%= lblShortlistedCount.ClientID %>').innerText) || 0;
            const selectedCount = parseInt(document.getElementById('<%= lblSelectedCount.ClientID %>').innerText) || 0;
            const placedCount = parseInt(document.getElementById('<%= lblPlacedCount.ClientID %>').innerText) || 0;

            // Status Chart
            const statusCtx = document.getElementById('statusChart').getContext('2d');
            if (statusChart) statusChart.destroy();
            statusChart = new Chart(statusCtx, {
                type: 'doughnut',
                data: {
                    labels: ['Applications', 'Shortlisted', 'Selected', 'Placed'],
                    datasets: [{
                        data: [applicationsCount, shortlistedCount, selectedCount, placedCount],
                        backgroundColor: ['#003366', '#1976d2', '#28a745', '#17a2b8'],
                        borderWidth: 0,
                        hoverOffset: 10
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: true,
                    plugins: {
                        legend: {
                            position: 'bottom',
                            labels: {
                                font: { size: 12 },
                                padding: 15
                            }
                        },
                        tooltip: {
                            callbacks: {
                                label: function(context) {
                                    const label = context.label || '';
                                    const value = context.raw || 0;
                                    const total = context.dataset.data.reduce((a, b) => a + b, 0);
                                    const percentage = total > 0 ? ((value / total) * 100).toFixed(1) : 0;
                                    return `${label}: ${value} (${percentage}%)`;
                                }
                            }
                        }
                    }
                }
            });

            // Round-wise Performance Chart Data
            const roundsLabels = document.getElementById('<%= hfRoundsLabels.ClientID %>').value.split(',');
            const roundsData = document.getElementById('<%= hfRoundsData.ClientID %>').value.split(',').map(Number);

            if (roundsLabels.length > 0 && roundsLabels[0] !== '') {
                const roundsCtx = document.getElementById('roundsChart').getContext('2d');
                if (roundsChart) roundsChart.destroy();
                roundsChart = new Chart(roundsCtx, {
                    type: 'bar',
                    data: {
                        labels: roundsLabels,
                        datasets: [{
                            label: 'Status',
                            data: roundsData,
                            backgroundColor: ['#003366', '#1976d2', '#28a745', '#ffc107', '#17a2b8'],
                            borderRadius: 8,
                            borderWidth: 0
                        }]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: true,
                        plugins: {
                            legend: { display: false },
                            tooltip: {
                                callbacks: {
                                    label: function(context) {
                                        const value = context.raw || 0;
                                        return `Status: ${value === 1 ? 'Selected' : 'Not Selected'}`;
                                    }
                                }
                            }
                        },
                        scales: {
                            y: {
                                beginAtZero: true,
                                max: 1,
                                ticks: {
                                    stepSize: 1,
                                    callback: function(value) {
                                        return value === 1 ? 'Selected' : 'Not Selected';
                                    }
                                },
                                title: {
                                    display: true,
                                    text: 'Selection Status'
                                }
                            },
                            x: {
                                title: {
                                    display: true,
                                    text: 'Rounds'
                                }
                            }
                        }
                    }
                });
            }
        }

        // Load charts when page is ready
        document.addEventListener('DOMContentLoaded', function() {
            loadCharts();
        });
    </script>
</asp:Content>