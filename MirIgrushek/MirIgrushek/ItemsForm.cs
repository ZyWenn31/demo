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
    public partial class ItemsForm : Form
    {
        private int _userId;
        private string _fullName;
        private string _role;

        public ItemsForm(int userId, string fullName, string role)
        {
            InitializeComponent();
            _userId = userId;
            _fullName = fullName;
            _role = role;
        }

        private void ItemsForm_Load(object sender, EventArgs e)
        {
            lblFullName.Text = _fullName;
            btnAddItem.Visible = _role == "Администратор";

            bool hasFilter = _role == "Менеджер" || _role == "Администратор";
            txtSearch.Visible = hasFilter;
            cmbFilter.Visible = hasFilter;
            cmbSort.Visible = hasFilter;

            if (hasFilter)
            {
                LoadDiscountFilters();

                // АДАПТАЦИЯ: сортировка — по цене и количеству на складе
                cmbSort.Items.AddRange(new string[] {
                    "Без сортировки",
                    "Цена: по возрастанию",
                    "Цена: по убыванию",
                    "Количество: по возрастанию",
                    "Количество: по убыванию"
                });
                cmbSort.SelectedIndex = 0;

                txtSearch.TextChanged += (s, args) => LoadItems();
                cmbFilter.SelectedIndexChanged += (s, args) => LoadItems();
                cmbSort.SelectedIndexChanged += (s, args) => LoadItems();
            }

            LoadItems();
        }

        private void btnAddItem_Click(object sender, EventArgs e)
        {
            foreach (Form form in Application.OpenForms)
            {
                if (form is ItemEditForm)
                {
                    form.BringToFront();
                    return;
                }
            }

            var editForm = new ItemEditForm(0);
            if (editForm.ShowDialog() == DialogResult.OK)
                LoadItems();
        }

        // АДАПТАЦИЯ: фильтр — статические диапазоны скидки (не из БД)
        // Диапазоны: 0-10.99%, 11-14.99%, 15% и более
        private void LoadDiscountFilters()
        {
            cmbFilter.Items.Clear();
            cmbFilter.Items.Add("Все диапазоны");
            cmbFilter.Items.Add("0-10,99%");
            cmbFilter.Items.Add("11-14,99%");
            cmbFilter.Items.Add("15% и более");
            cmbFilter.SelectedIndex = 0;
        }

        public void DisposeAllCards()
        {
            foreach (Control ctrl in flpItems.Controls)
            {
                if (ctrl is ItemCard card)
                {
                    card.DisposeImage();
                }
            }
            flpItems.Controls.Clear();
        }

        private void LoadItems()
        {
            flpItems.Controls.Clear();

            string search = txtSearch.Visible ? txtSearch.Text.Trim() : "";

            // АДАПТАЦИЯ: фильтр по диапазону скидки (подставляется как часть WHERE)
            // Границы диапазонов: 11 и 15
            string discountFilter = "";
            if (cmbFilter.Visible && cmbFilter.SelectedIndex > 0)
            {
                switch (cmbFilter.SelectedIndex)
                {
                    case 1: discountFilter = "AND discount >= 0 AND discount < 11"; break;
                    case 2: discountFilter = "AND discount >= 11 AND discount < 15"; break;
                    case 3: discountFilter = "AND discount >= 15"; break;
                }
            }

            // АДАПТАЦИЯ: сортировка — столбцы price, item_count
            string orderBy = "";
            if (cmbSort.Visible)
            {
                switch (cmbSort.SelectedIndex)
                {
                    case 1: orderBy = "ORDER BY price ASC"; break;
                    case 2: orderBy = "ORDER BY price DESC"; break;
                    case 3: orderBy = "ORDER BY item_count ASC"; break;
                    case 4: orderBy = "ORDER BY item_count DESC"; break;
                }
            }

            try
            {
                using (var conn = DatabaseHelper.GetConnection())
                {
                    conn.Open();

                    // ЗАПРОС: SELECT — список предметов с учётом поиска, фильтра и сортировки
                    // АДАПТАЦИЯ: таблица item; столбцы id, item_name, category, discription,
                    //            proizvoditel, postavshik, price, measurement, item_count, discount, photo.
                    //            Поиск (ILIKE) — по всем текстовым столбцам; фильтр — по диапазону скидки.
                    string query = $@"SELECT id, item_name, category, discription, proizvoditel, 
                postavshik, price, measurement, item_count, discount, photo 
                FROM item
                WHERE (@search = '' OR item_name ILIKE @searchPattern 
                    OR category ILIKE @searchPattern
                    OR discription ILIKE @searchPattern
                    OR proizvoditel ILIKE @searchPattern
                    OR postavshik ILIKE @searchPattern)
                {discountFilter}
                {orderBy}";

                    using (var cmd = new NpgsqlCommand(query, conn))
                    {
                        // ПАРАМЕТРЫ: строка поиска из элементов фильтра
                        cmd.Parameters.AddWithValue("search", search);
                        cmd.Parameters.AddWithValue("searchPattern", $"%{search}%");

                        using (var reader = cmd.ExecuteReader())
                        {
                            while (reader.Read())
                            {
                                int id = reader.GetInt32(0);
                                string itemName = reader.GetString(1);
                                string category = reader.GetString(2);
                                string description = reader.GetString(3);
                                string producer = reader.GetString(4);
                                string supplierValue = reader.GetString(5);
                                int price = reader.GetInt32(6);
                                string measurement = reader.GetString(7);
                                int itemCount = reader.GetInt32(8);
                                int discount = reader.GetInt32(9);
                                string photoName = reader.GetString(10);

                                Image photo = null;
                                string photoPath = System.IO.Path.Combine(Application.StartupPath, "images", photoName);
                                if (System.IO.File.Exists(photoPath))
                                    photo = Image.FromFile(photoPath);
                                else
                                    photo = Image.FromFile(System.IO.Path.Combine(Application.StartupPath, "images", "picture.png"));

                                var card = new ItemCard();
                                card.Width = flpItems.ClientSize.Width - 20;
                                card.SetData(id, category, itemName, description, producer, supplierValue, price, measurement, itemCount, discount, photo);
                                if (_role == "Администратор")
                                {
                                    card.Click += (s, e) =>
                                    {
                                        foreach (Form form in Application.OpenForms)
                                        {
                                            if (form is ItemEditForm)
                                            {
                                                form.BringToFront();
                                                return;
                                            }
                                        }

                                        var editForm = new ItemEditForm(card.ItemId);
                                        if (editForm.ShowDialog() == DialogResult.OK)
                                            LoadItems();
                                    };
                                }
                                flpItems.Controls.Add(card);
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show("Ошибка загрузки товаров: " + ex.Message, "Ошибка",
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private void btnLogout_Click(object sender, EventArgs e)
        {
            this.Close();
        }

        private void btnOrders_Click(object sender, EventArgs e)
        {
            var ordersForm = new OrdersForm(_fullName, _role);
            ordersForm.ShowDialog();
        }
    }
}
