using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Drawing;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Forms;
using Npgsql;

namespace MebelOrg
{
    public partial class OrdersForm : Form
    {
        private string _fullName;
        private string _role;

        public OrdersForm(string fullName, string role)
        {
            InitializeComponent();
            _fullName = fullName;
            _role = role;
        }

        private void OrdersForm_Load(object sender, EventArgs e)
        {
            lblFullName.Text = _fullName;
            btnAddOrder.Visible = _role == "Администратор";
            LoadOrders();
        }

        private void LoadOrders()
        {
            flpOrders.Controls.Clear();

            try
            {
                using (var conn = DatabaseHelper.GetConnection())
                {
                    conn.Open();

                    // ЗАПРОС: SELECT с JOIN — список заказов вместе с адресом пункта выдачи
                    // АДАПТАЦИЯ: таблица orders (o) + таблица pick_up_point (p);
                    //            столбцы o.id, o.code, o.status, o.order_date, o.delivery_date,
                    //            o.pick_up_id; адрес собирается из p.city, p.street, p.home_number
                    string query = @"SELECT o.id, o.code, o.status, 
                        p.city || ', ' || p.street || ', ' || p.home_number,
                        o.order_date, o.delivery_date
                        FROM orders o
                        JOIN pick_up_point p ON p.id = o.pick_up_id
                        ORDER BY o.id";

                    using (var cmd = new NpgsqlCommand(query, conn))
                    using (var reader = cmd.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            int orderId = reader.GetInt32(0);
                            string article = reader.GetInt32(1).ToString();
                            string status = reader.GetString(2).Trim();
                            string address = reader.GetString(3);
                            string orderDate = reader.GetDateTime(4).ToString("dd.MM.yyyy");
                            string deliveryDate = reader.GetDateTime(5).ToString("dd.MM.yyyy");

                            var card = new OrderCard();
                            card.Width = flpOrders.ClientSize.Width - 20;
                            card.SetData(orderId, article, status, address, orderDate, deliveryDate);

                            if (_role == "Администратор")
                            {
                                card.Click += (s, e) =>
                                {
                                    foreach (Form form in Application.OpenForms)
                                    {
                                        if (form is OrderEditForm)
                                        {
                                            form.BringToFront();
                                            return;
                                        }
                                    }
                                    var editForm = new OrderEditForm(card.OrderId);
                                    if (editForm.ShowDialog() == DialogResult.OK)
                                        LoadOrders();
                                };
                            }

                            flpOrders.Controls.Add(card);
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show("Ошибка загрузки заказов: " + ex.Message, "Ошибка",
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private void btnAddOrder_Click(object sender, EventArgs e)
        {
            foreach (Form form in Application.OpenForms)
            {
                if (form is OrderEditForm)
                {
                    form.BringToFront();
                    return;
                }
            }
            var editForm = new OrderEditForm(0);
            if (editForm.ShowDialog() == DialogResult.OK)
                LoadOrders();
        }

        private void btnBack_Click(object sender, EventArgs e)
        {
            this.Close();
        }
    }
}
