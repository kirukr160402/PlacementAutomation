<%@ Page Title="View Training Students" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="ViewTrainingStudents.aspx.cs" Inherits="Placement_Automation.ViewTrainingStudents" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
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
            padding: 30px;
            text-align: center;
        }
        .content {
            padding: 30px;
        }
        .info-card {
            background: linear-gradient(135deg, #f5f9ff 0%, #e3f2fd 100%);
            padding: 20px;
            border-radius: 15px;
            margin-bottom: 25px;
            border: 2px solid #e0e7ff;
        }
        .info-row {
            display: flex;
            margin-bottom: 10px;
            flex-wrap: wrap;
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
        .student-table {
            width: 100%;
            border-collapse: collapse;
            border: 2px solid #e0e7ff;
        }
        .student-table th {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
            padding: 12px;
            text-align: left;
        }
        .student-table td {
            padding: 10px;
            border-bottom: 1px solid #e0e7ff;
        }
        .student-table tr:hover {
            background: #f5f9ff;
        }
        .btn-back {
            background: linear-gradient(135deg, #003366 0%, #1976d2 100%);
            color: white;
            padding: 10px 25px;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            margin-bottom: 20px;
        }
        .counter {
            background: #28a745;
            color: white;
            padding: 5px 12px;
            border-radius: 20px;
            margin-left: 10px;
        }
        .grid-pager {
            padding: 15px;
            text-align: center;
            background: #f5f9ff;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="container">
        <div class="header">
            <h2>📚 Training Beneficiaries</h2>
            <p>View students who attended the training session</p>
        </div>
        <div class="content">
            <asp:Button ID="btnBack" runat="server" Text="← Back to Trainings" CssClass="btn-back" OnClick="btnBack_Click" />
            
            <div class="info-card">
                <div class="info-row">
                    <div class="info-label">Training Title:</div>
                    <div class="info-value"><asp:Label ID="lblTrainingTitle" runat="server" Font-Bold="true"></asp:Label></div>
                </div>
                <div class="info-row">
                    <div class="info-label">Resource Person:</div>
                    <div class="info-value"><asp:Label ID="lblResourcePerson" runat="server"></asp:Label></div>
                </div>
                <div class="info-row">
                    <div class="info-label">Date:</div>
                    <div class="info-value"><asp:Label ID="lblDate" runat="server"></asp:Label></div>
                </div>
                <div class="info-row">
                    <div class="info-label">Venue:</div>
                    <div class="info-value"><asp:Label ID="lblVenue" runat="server"></asp:Label></div>
                </div>
                <div class="info-row">
                    <div class="info-label">Total Beneficiaries:</div>
                    <div class="info-value"><asp:Label ID="lblTotal" runat="server" CssClass="counter"></asp:Label></div>
                </div>
            </div>
            
            <asp:GridView ID="gvStudents" runat="server" AutoGenerateColumns="false" 
                CssClass="student-table" AllowPaging="true" PageSize="20"
                OnPageIndexChanging="gvStudents_PageIndexChanging"
                EmptyDataText="No students found for this training session">
                <Columns>
                    <asp:TemplateField HeaderText="S.No">
                        <ItemTemplate><%# Container.DataItemIndex + 1 %></ItemTemplate>
                    </asp:TemplateField>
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
    </div>
</asp:Content>