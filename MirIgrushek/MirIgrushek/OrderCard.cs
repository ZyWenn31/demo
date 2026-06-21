using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Drawing;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Forms;

namespace MebelOrg
{
    public partial class OrderCard : UserControl
    {
        public int OrderId { get; set; }

        public OrderCard()
        {
            InitializeComponent();
            this.BackColor = Color.White;
            this.Margin = new Padding(5);
            this.BorderStyle = BorderStyle.FixedSingle;
        }

        public void SetData(int orderId, string article, string status,
            string address, string orderDate, string deliveryDate)
        {
            OrderId = orderId;

            lblArticle.Text = $"Артикул заказа: {article}";
            lblStatus.Text = $"Статус заказа: {status}";
            lblAddress.Text = $"Адрес пункта выдачи: {address}";
            lblOrderDate.Text = $"Дата заказа: {orderDate}";
            lblDeliveryDate.Text = $"Дата доставки: {deliveryDate}";

            foreach (Control ctrl in this.Controls)
                ctrl.Click += (s, e) => this.OnClick(e);
        }
    }
}
