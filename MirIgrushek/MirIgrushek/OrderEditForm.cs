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
    public partial class OrderEditForm : Form
    {
        private int _orderId;

        public OrderEditForm(int orderId = 0)
        {
            InitializeComponent();
            _orderId = orderId;
        }

        private void OrderEditForm_Load(object sender, EventArgs e)
        {
            LoadStatuses();
            LoadAddresses();

            btnDelete.Visible = _orderId > 0;

            if (_orderId == 0)
            {
                this.Text = "Добавление заказа";
                txtId.Visible = false;
                lblId.Visible = false;
            }
            else
            {
                this.Text = "Редактирование заказа";
                txtId.ReadOnly = true;
                LoadOrderData();
            }
        }

        private void LoadStatuses()
        {
            cmbStatus.Items.Clear();
            cmbStatus.Items.AddRange(new string[] { "Новый", "Завершен", "Отменен" });
        }

        private void LoadAddresses()
        {
            cmbAddress.Items.Clear();
            try
            {
                using (var conn = DatabaseHelper.GetConnection())
                {
                    conn.Open();

                    // ЗАПРОС: SELECT — список пунктов выдачи для выпадающего списка
                    // АДАПТАЦИЯ: таблица pick_up_point; столбцы id, city, street, home_number
                    string query = @"SELECT id, city || ', ' || street || ', ' || home_number 
                                    FROM pick_up_point ORDER BY id";
                    using (var cmd = new NpgsqlCommand(query, conn))
                    using (var reader = cmd.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            cmbAddress.Items.Add(new ComboBoxItem
                            {
                                Id = reader.GetInt32(0),
                                Text = reader.GetString(1)
                            });
                        }
                    }
                }
                cmbAddress.DisplayMember = "Text";
                cmbAddress.ValueMember = "Id";
            }
            catch (Exception ex)
            {
                MessageBox.Show("Ошибка загрузки адресов: " + ex.Message, "Ошибка",
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private void LoadOrderData()
        {
            try
            {
                using (var conn = DatabaseHelper.GetConnection())
                {
                    conn.Open();

                    // ЗАПРОС: SELECT — данные одного заказа по ID для заполнения формы
                    // АДАПТАЦИЯ: таблица orders; столбцы id, code, status, pick_up_id,
                    //            order_date, delivery_date
                    string query = "SELECT id, code, status, pick_up_id, order_date, delivery_date FROM orders WHERE id = @id";
                    using (var cmd = new NpgsqlCommand(query, conn))
                    {
                        // ПАРАМЕТРЫ: ID редактируемого заказа
                        cmd.Parameters.AddWithValue("id", _orderId);
                        using (var reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                txtId.Text = reader.GetInt32(0).ToString();
                                txtArticle.Text = reader.GetInt32(1).ToString();
                                cmbStatus.Text = reader.GetString(2).Trim();
                                dtpOrderDate.Value = reader.GetDateTime(4);
                                dtpDeliveryDate.Value = reader.GetDateTime(5);

                                int pickUpId = reader.GetInt32(3);
                                foreach (ComboBoxItem item in cmbAddress.Items)
                                {
                                    if (item.Id == pickUpId)
                                    {
                                        cmbAddress.SelectedItem = item;
                                        break;
                                    }
                                }
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show("Ошибка загрузки заказа: " + ex.Message, "Ошибка",
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private void btnSave_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrWhiteSpace(txtArticle.Text))
            {
                MessageBox.Show("Введите артикул заказа.", "Ошибка",
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
                return;
            }
            if (cmbStatus.SelectedIndex < 0)
            {
                MessageBox.Show("Выберите статус заказа.", "Ошибка",
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
                return;
            }
            if (cmbAddress.SelectedIndex < 0)
            {
                MessageBox.Show("Выберите адрес пункта выдачи.", "Ошибка",
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
                return;
            }

            try
            {
                int pickUpId = ((ComboBoxItem)cmbAddress.SelectedItem).Id;

                using (var conn = DatabaseHelper.GetConnection())
                {
                    conn.Open();
                    string query;

                    if (_orderId == 0)
                    {
                        // ЗАПРОС: INSERT — добавление нового заказа
                        // АДАПТАЦИЯ: таблица orders; столбцы code, status, pick_up_id,
                        //            order_date, delivery_date и соответствующие @параметры
                        query = @"INSERT INTO orders (code, status, pick_up_id, order_date, delivery_date)
                                  VALUES (@code, @status, @pickUpId, @orderDate, @deliveryDate)";
                    }
                    else
                    {
                        // ЗАПРОС: UPDATE — обновление существующего заказа по ID
                        // АДАПТАЦИЯ: таблица orders; пары столбец=@параметр
                        query = @"UPDATE orders SET code=@code, status=@status, pick_up_id=@pickUpId,
                                  order_date=@orderDate, delivery_date=@deliveryDate
                                  WHERE id=@id";
                    }

                    using (var cmd = new NpgsqlCommand(query, conn))
                    {
                        // ПАРАМЕТРЫ: значения из полей формы для столбцов заказа
                        cmd.Parameters.AddWithValue("code", int.Parse(txtArticle.Text.Trim()));
                        cmd.Parameters.AddWithValue("status", cmbStatus.Text);
                        cmd.Parameters.AddWithValue("pickUpId", pickUpId);
                        cmd.Parameters.AddWithValue("orderDate", dtpOrderDate.Value.Date);
                        cmd.Parameters.AddWithValue("deliveryDate", dtpDeliveryDate.Value.Date);
                        if (_orderId > 0)
                            cmd.Parameters.AddWithValue("id", _orderId);

                        cmd.ExecuteNonQuery();
                    }
                }

                MessageBox.Show(_orderId == 0 ? "Заказ успешно добавлен!" : "Заказ успешно обновлён!",
                    "Информация", MessageBoxButtons.OK, MessageBoxIcon.Information);
                this.DialogResult = DialogResult.OK;
                this.Close();
            }
            catch (Exception ex)
            {
                MessageBox.Show("Ошибка сохранения: " + ex.Message, "Ошибка",
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private void btnDelete_Click(object sender, EventArgs e)
        {
            var confirm = MessageBox.Show(
                "Вы уверены, что хотите удалить этот заказ? Это действие необратимо.",
                "Предупреждение",
                MessageBoxButtons.YesNo,
                MessageBoxIcon.Warning);

            if (confirm != DialogResult.Yes) return;

            try
            {
                using (var conn = DatabaseHelper.GetConnection())
                {
                    conn.Open();

                    // ЗАПРОС: DELETE — удаление заказа по ID
                    // АДАПТАЦИЯ: таблица orders; столбец id
                    string query = "DELETE FROM orders WHERE id = @id";
                    using (var cmd = new NpgsqlCommand(query, conn))
                    {
                        // ПАРАМЕТРЫ: ID удаляемого заказа
                        cmd.Parameters.AddWithValue("id", _orderId);
                        cmd.ExecuteNonQuery();
                    }
                }

                MessageBox.Show("Заказ успешно удалён.", "Информация",
                    MessageBoxButtons.OK, MessageBoxIcon.Information);
                this.DialogResult = DialogResult.OK;
                this.Close();
            }
            catch (Exception ex)
            {
                MessageBox.Show("Ошибка удаления: " + ex.Message, "Ошибка",
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private void btnBack_Click(object sender, EventArgs e)
        {
            this.Close();
        }
    }

    public class ComboBoxItem
    {
        public int Id { get; set; }
        public string Text { get; set; }
        public override string ToString() => Text;
    }
}
