using System;
using System.Collections;
using System.Collections.Generic;
using System.Globalization;
using System.Text;
using System.Web;
using System.Web.Script.Serialization;
using System.Web.UI;

namespace BACKENDPART2
{
    public partial class Claim_Details : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // Build dashboard model from Session when available
            int totalClaims = 0;
            int paidCount = 0;
            int rejectedCount = 0;
            decimal totalAmountSum = 0m;

            // If Contact.aspx stored a ClaimsList in session, try to use it.
            object claimsObj = Session["ClaimsList"];
            if (claimsObj is IList claimsList)
            {
                totalClaims = claimsList.Count;
                foreach (var item in claimsList)
                {
                    if (item == null) continue;
                    var t = item.GetType();

                    // try to read Status
                    var statusProp = t.GetProperty("Status");
                    if (statusProp != null)
                    {
                        var statusVal = statusProp.GetValue(item) as string;
                        if (!string.IsNullOrEmpty(statusVal))
                        {
                            if (string.Equals(statusVal, "Approved", StringComparison.OrdinalIgnoreCase) ||
                                string.Equals(statusVal, "Paid", StringComparison.OrdinalIgnoreCase))
                            {
                                paidCount++;
                            }
                            else if (string.Equals(statusVal, "Rejected", StringComparison.OrdinalIgnoreCase))
                            {
                                rejectedCount++;
                            }
                        }
                    }

                    // try to read Amount
                    var amountProp = t.GetProperty("Amount");
                    if (amountProp != null)
                    {
                        var a = amountProp.GetValue(item);
                        if (a != null)
                        {
                            decimal parsed = 0m;
                            if (a is decimal dec) parsed = dec;
                            else if (a is double dbl) parsed = (decimal)dbl;
                            else if (a is float fl) parsed = (decimal)fl;
                            else if (a is int i) parsed = i;
                            else
                            {
                                decimal.TryParse(Convert.ToString(a, CultureInfo.InvariantCulture), NumberStyles.Any, CultureInfo.InvariantCulture, out parsed);
                            }
                            totalAmountSum += parsed;
                        }
                    }
                }
            }
            else
            {
                // No collection — try derive from single recent submission stored in session
                if (Session["TotalAmount"] is decimal singleAmount)
                {
                    totalClaims = 1;
                    totalAmountSum = singleAmount;
                    // try to infer status flags from session if present (not available by default)
                }
            }

            // safe defaults if nothing in session
            if (totalClaims == 0)
            {
                totalClaims = 1880; // sample fallback
                paidCount = (int)Math.Round(totalClaims * 0.82);
                rejectedCount = 612;
                totalAmountSum = 1880 * 10450m; // sample
            }

            decimal avgCost = totalClaims > 0 ? Math.Round(totalAmountSum / totalClaims, 2) : 0m;
            double paidPercent = totalClaims > 0 ? Math.Round((double)paidCount / totalClaims * 100.0, 1) : 0.0;

            // sample chart series can be replaced by real data when available
            var chartChannels = new Dictionary<string, object>
            {
                { "labels", new[] { "Agency", "Direct", "Group" } },
                { "series", new[] {
                    new { label = "2024", color = "#f5b041", data = new[] { 270, 50, 220 } },
                    new { label = "2025", color = "#e74c3c", data = new[] { 360, 60, 330 } }
                } }
            };

            var chartRegions = new Dictionary<string, object>
            {
                { "labels", new[] { "Northern", "Central", "Medical" } },
                { "series", new[] {
                    new { label = "2024", color = "#f5b041", data = new[] { 15, 3, 17 } },
                    new { label = "2025", color = "#e74c3c", data = new[] { 20, 4, 23 } }
                } }
            };

            var chartClasses = new Dictionary<string, object>
            {
                { "labels", new[] { "Medical" } },
                { "series", new[] {
                    new { label = "2024", color = "#f5b041", data = new[] { 310 } },
                    new { label = "2025", color = "#e74c3c", data = new[] { 240 } },
                    new { label = "Other", color = "#1b4f9c", data = new[] { 120 } }
                } }
            };

            // average gauge target
            decimal avgValue = avgCost;
            decimal maxValue = Math.Max(avgValue * 1.5m, 100000m);

            // user submission snapshot (if any)
            var submission = new Dictionary<string, object>
            {
                { "claimIssue", Session["ClaimIssue"] as string ?? "" },
                { "claimType", Session["ClaimType"] as string ?? "" },
                { "email", Session["Email"] as string ?? "" },
                { "name", Session["Name"] as string ?? "" },
                { "surname", Session["Surname"] as string ?? "" },
                { "contractId", Session["ContractId"] as string ?? "" },
                { "totalAmount", Session["TotalAmount"] is decimal ta ? ta : (object) null }
            };

            // assemble dashboard payload
            var payload = new Dictionary<string, object>
            {
                { "totalClaims", totalClaims },
                { "paidPercent", paidPercent },
                { "rejectedCount", rejectedCount },
                { "avgCost", avgCost },
                { "avgValue", avgValue },
                { "maxValue", maxValue },
                { "chartChannels", chartChannels },
                { "chartRegions", chartRegions },
                { "chartClasses", chartClasses },
                { "submission", submission }
            };

            var serializer = new JavaScriptSerializer();
            string json = serializer.Serialize(payload);

            // register JS variable for client script
            // Use RegisterClientScriptBlock so the data is available before inline initialization script runs
            string script = "window.__DASHBOARD_DATA__ = " + json + ";";
            if (!ClientScript.IsClientScriptBlockRegistered("initDashboardData"))
            {
                ClientScript.RegisterClientScriptBlock(this.GetType(), "initDashboardData", script, true);
            }
        }
    }
}