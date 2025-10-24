<%@ Page Title="Claims Dashboard" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Claim Details.aspx.cs" Inherits="BACKENDPART2.Claim_Details" %>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <main class="dashboard-container">
        <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:12px;">
            <h1 class="dashboard-title" style="margin:0">Claims Dashboard</h1>
            <div>
                <a class="btn btn-outline" href="Default.aspx">Home</a>
                <a class="btn btn-outline" href="About.aspx">Submit Claim</a>
                <a class="btn btn-primary" href="Contact.aspx">Claims History</a>
            </div>
        </div>

        <div class="grid">
            <section class="card overview-card" aria-labelledby="statusOverviewTitle">
                <h2 id="statusOverviewTitle">Status Overview</h2>
                <table class="overview-table" role="table" aria-label="Status overview metrics">
                    <tbody>
                        <tr><td>Key Metrics</td><td class="numeric" id="metricTotalClaims">—</td></tr>
                        <tr><td>Claims Paid (Count)</td><td class="numeric" id="metricPaidPercent">—</td></tr>
                        <tr><td>Claims Rejected</td><td class="numeric" id="metricRejected">—</td></tr>
                        <tr><td>Avg Cost Per Claim</td><td class="numeric" id="metricAvgCost">—</td></tr>
                    </tbody>
                </table>
            </section>

            <section class="card chart-card" aria-labelledby="claimsByChannelTitle">
                <h2 id="claimsByChannelTitle">Claims by Channel</h2>
                <canvas id="chartChannel" aria-label="Claims by channel bar chart" role="img"></canvas>
            </section>

            <section class="card chart-card" aria-labelledby="claimsByRegionTitle">
                <h2 id="claimsByRegionTitle">Claims by Region</h2>
                <canvas id="chartRegion" aria-label="Claims by region bar chart" role="img"></canvas>
            </section>

            <section class="card chart-card" aria-labelledby="claimsByClassTitle">
                <h2 id="claimsByClassTitle">Claims by Main Class</h2>
                <canvas id="chartClass" aria-label="Claims by main class bar chart" role="img"></canvas>
            </section>

            <section class="card gauge-card" aria-labelledby="avgCostTitle">
                <h2 id="avgCostTitle">Average Cost Per Claim</h2>
                <canvas id="chartGauge" aria-label="Average cost gauge" role="img" height="180"></canvas>
                <div class="gauge-value" id="gaugeValue">R&nbsp;—</div>
            </section>
        </div>
    </main>

    <style>
        /* Page-specific lightweight styles */
        .dashboard-container { max-width:1200px; margin:28px auto; padding:16px; font-family:"Segoe UI", Roboto, Arial, sans-serif; }
        .dashboard-title { font-size:34px; color:#1f2d3d; text-align:center; margin-bottom:20px; }
        .grid { display:grid; grid-template-columns: 1fr 2fr; grid-gap:18px; align-items:start; }
        .card { background:#fff; border-radius:10px; padding:16px; border:1px solid #eef1f3; box-shadow:0 6px 18px rgba(0,0,0,0.04); }
        .overview-card { max-height:240px; }
        .overview-table { width:100%; border-collapse:collapse; font-size:15px; }
        .overview-table td { padding:12px 10px; border-top:1px solid #f2f4f6; }
        .overview-table tr:first-child td { border-top:0; font-weight:600; }
        .overview-table .numeric { text-align:right; font-weight:700; color:#1b4f9c; }

        .chart-card h2, .overview-card h2, .gauge-card h2 { font-size:16px; margin:0 0 12px 0; color:#24323f; }
        .chart-card canvas { width:100% !important; height:260px !important; }

        .gauge-card { display:flex; flex-direction:column; align-items:center; justify-content:center; }
        .gauge-value { margin-top:8px; font-size:20px; font-weight:700; color:#1b4f9c; }

        /* layout for lower grid */
        @media (min-width: 980px) {
            .grid { grid-template-columns: 1fr 1fr; grid-auto-rows: minmax(220px, auto); }
            .chart-card:nth-child(2) { grid-column: 2 / 3; }
            .overview-card { grid-column: 1 / 2; }
            .chart-card:nth-child(3) { grid-column: 1 / 2; }
            .chart-card:nth-child(4) { grid-column: 2 / 3; }
            .gauge-card { grid-column: 2 / 3; }
        }

        @media (max-width: 979px) {
            .grid { grid-template-columns: 1fr; }
            .chart-card canvas { height:240px !important; }
        }

        /* simple button styles to match other pages */
        .btn { display:inline-block; padding:8px 12px; border-radius:6px; text-decoration:none; margin-left:6px; font-weight:600; }
        .btn-primary { background:#1b4f9c; color:#fff; }
        .btn-outline { background:#fff; color:#1b4f9c; border:1px solid #d7e3f6; }
    </style>

    <!-- Chart.js CDN -->
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

    <!-- Dashboard initialization script uses server-injected DASHBOARD_DATA -->
    <script>
        (function () {
            // read server-provided data object
            var data = window.__DASHBOARD_DATA__ || {};

            // update overview metrics
            document.getElementById('metricTotalClaims').textContent = data.totalClaims !== undefined ? data.totalClaims : '—';
            document.getElementById('metricPaidPercent').textContent = data.paidPercent !== undefined ? data.paidPercent + '%' : '—';
            document.getElementById('metricRejected').textContent = data.rejectedCount !== undefined ? data.rejectedCount : '—';
            document.getElementById('metricAvgCost').textContent = data.avgCost !== undefined ? ('R' + Number(data.avgCost).toLocaleString()) : '—';

            // colors
            var amber = '#f5b041', red = '#e74c3c', blue = '#1b4f9c';

            // Channel chart
            var channelLabels = data.chartChannels && data.chartChannels.labels || ['Agency', 'Direct', 'Group'];
            var channelDatasets = [];
            if (data.chartChannels && data.chartChannels.series) {
                data.chartChannels.series.forEach(function (s) {
                    channelDatasets.push({ label: s.label, backgroundColor: s.color, data: s.data });
                });
            } else {
                channelDatasets = [
                    { label: '2024', backgroundColor: amber, data: [270, 50, 220] },
                    { label: '2025', backgroundColor: red, data: [360, 60, 330] }
                ];
            }
            var ctxChannel = document.getElementById('chartChannel').getContext('2d');
            new Chart(ctxChannel, { type: 'bar', data: { labels: channelLabels, datasets: channelDatasets }, options: { responsive: true, maintainAspectRatio: false, scales: { y: { beginAtZero: true } }, plugins: { legend: { position: 'top' } } } });

            // Region chart
            var regionLabels = data.chartRegions && data.chartRegions.labels || ['Northern', 'Central', 'Medical'];
            var regionDatasets = [];
            if (data.chartRegions && data.chartRegions.series) {
                data.chartRegions.series.forEach(function (s) {
                    regionDatasets.push({ label: s.label, backgroundColor: s.color, data: s.data });
                });
            } else {
                regionDatasets = [
                    { label: '2024', backgroundColor: amber, data: [15, 3, 17] },
                    { label: '2025', backgroundColor: red, data: [20, 4, 23] }
                ];
            }
            var ctxRegion = document.getElementById('chartRegion').getContext('2d');
            new Chart(ctxRegion, { type: 'bar', data: { labels: regionLabels, datasets: regionDatasets }, options: { responsive: true, maintainAspectRatio: false, scales: { y: { beginAtZero: true } }, plugins: { legend: { position: 'top' } } } });

            // Main class chart
            var classLabels = data.chartClasses && data.chartClasses.labels || ['Medical'];
            var classDatasets = [];
            if (data.chartClasses && data.chartClasses.series) {
                data.chartClasses.series.forEach(function (s) {
                    classDatasets.push({ label: s.label, backgroundColor: s.color, data: s.data });
                });
            } else {
                classDatasets = [
                    { label: '2024', backgroundColor: amber, data: [310] },
                    { label: '2025', backgroundColor: red, data: [240] },
                    { label: 'Other', backgroundColor: blue, data: [120] }
                ];
            }
            var ctxClass = document.getElementById('chartClass').getContext('2d');
            new Chart(ctxClass, { type: 'bar', data: { labels: classLabels, datasets: classDatasets }, options: { responsive: true, maintainAspectRatio: false, scales: { y: { beginAtZero: true } }, plugins: { legend: { position: 'top' } } } });

            // Gauge
            var avgValue = data.avgValue !== undefined ? data.avgValue : 86732;
            var maxValue = data.maxValue !== undefined ? data.maxValue : 100000;
            var ctxGauge = document.getElementById('chartGauge').getContext('2d');
            new Chart(ctxGauge, {
                type: 'doughnut',
                data: { labels: ['Used', 'Remaining'], datasets: [{ data: [avgValue, Math.max(maxValue - avgValue, 0)], backgroundColor: [blue, amber], borderWidth: 0 }] },
                options: {
                    responsive: true, maintainAspectRatio: false, rotation: -Math.PI, circumference: Math.PI, cutout: '70%',
                    plugins: { legend: { display: false }, tooltip: { enabled: false } }
                }
            });
            document.getElementById('gaugeValue').textContent = 'R ' + Number(avgValue).toLocaleString();
        })();
    </script>
</asp:Content>