@'
using System;
using System.Security.Cryptography.X509Certificates;
using System.Xml;

namespace Modernize
{
    /// <summary>
    /// Adapter za kompatibilnost sa starijim pozivima potpisivanja.
    /// Sadrži više prečaca / uobičajenih potpisa koje stare aplikacije mogu pozivati.
    /// Sve metode prosljeđuju poziv na Modernize.SignHelper.SignXmlDocument.
    /// </summary>
    public static class SignAdapter
    {
        /// <summary>
        /// Uobičajeni naziv: SignXmlDocument(XmlDocument, X509Certificate2)
        /// </summary>
        public static void SignXmlDocument(XmlDocument doc, X509Certificate2 cert)
        {
            SignHelper.SignXmlDocument(doc, cert);
        }

        /// <summary>
        /// Kratki naziv: Sign(XmlDocument, X509Certificate2)
        /// </summary>
        public static void Sign(XmlDocument doc, X509Certificate2 cert)
        {
            SignHelper.SignXmlDocument(doc, cert);
        }

        /// <summary>
        /// Povratna varijanta: potpiši i vrati string (outer xml).
        /// </summary>
        public static string SignAndGetXml(XmlDocument doc, X509Certificate2 cert)
        {
            SignHelper.SignXmlDocument(doc, cert);
            return doc.OuterXml;
        }

        /// <summary>
        /// Legacy overload: sign by subject name (traži cert u store-u). 
        /// Koristi se ako stari kod poziva potpis bez prosljeđivanja certifikata.
        /// </summary>
        public static void SignBySubjectName(XmlDocument doc, string subjectName)
        {
            if (string.IsNullOrEmpty(subjectName)) throw new ArgumentNullException(nameof(subjectName));
            var store = new X509Store(StoreName.My, StoreLocation.CurrentUser);
            store.Open(OpenFlags.ReadOnly);
            try
            {
                var certs = store.Certificates.Find(X509FindType.FindBySubjectName, subjectName, false);
                if (certs == null || certs.Count == 0) throw new InvalidOperationException("Certificate not found: " + subjectName);
                SignHelper.SignXmlDocument(doc, certs[0]);
            }
            finally
            {
                store.Close();
            }
        }
    }
}
'@ | Set-Content -Encoding UTF8 -Path .\Modernize\SignAdapter.cs