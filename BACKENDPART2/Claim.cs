using System;

namespace BACKENDPART2
{
    public class Claim
    {
        public string ClaimId { get; set; }
        public string Type { get; set; }
        public decimal Amount { get; set; }
        public DateTime Date { get; set; }
        public string Status { get; set; } = "Pending";
        public string Feedback { get; set; }
        public string SubmittedByEmail { get; set; }
        public string SubmittedPhone { get; set; }    // added
        public string Name { get; set; }
        public string Surname { get; set; }
        public string Address { get; set; }
        public string ContractId { get; set; }
        public string RegisterFilePath { get; set; }
        public string AttachmentPath { get; set; }
    }
}