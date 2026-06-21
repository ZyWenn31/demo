using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Drawing;
using System.IO;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Forms;
using Npgsql;

namespace MebelOrg
{
    public partial class ItemEditForm : Form
    {
        private int _itemId;
        private string _oldPhotoPath = "";
        private string _newPhotoPath = "";

        public ItemEditForm(int itemId = 0)
        {
            InitializeComponent();
            _itemId = itemId;
        }

        private void ItemEditForm_Load(object sender, EventArgs e)
        {
            LoadCategories();
            LoadProducers();
            LoadSuppliers();

            if (_itemId == 0)
            {
                this.Text = "Добавление товара";
                txtId.Visible = false;
                lblId.Visible = false;
                LoadNextId();
                LoadPlaceholderPhoto();
            }
            else
            {
                this.Text = "Редактирование товара";
                txtId.ReadOnly = true;
                txtArticle.ReadOnly = true;
                LoadItemData();
            }

            btnDelete.Visible = _itemId > 0;
        }

        private void LoadCategories()
        {
            cmbCategory.Items.Clear();
            try
            {
                using (var conn = DatabaseHelper.GetConnection())
                {
                    conn.Open();
                    // ЗАПРОС: SELECT DISTINCT — категории для выпадающего списка
                    // АДАПТАЦИЯ: таблица item; столбец category
                    string query = "SELECT DISTINCT category FROM item ORDER BY category";
                    using (var cmd = new NpgsqlCommand(query, conn))
                    using (var reader = cmd.ExecuteReader())
                        while (reader.Read())
                            cmbCategory.Items.Add(reader.GetString(0));
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show("Ошибка загрузки категорий: " + ex.Message, "Ошибка",
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        // АДАПТАЦИЯ: производитель — выпадающий список (загрузка из БД)
        private void LoadProducers()
        {
            cmbProducer.Items.Clear();
            try
            {
                using (var conn = DatabaseHelper.GetConnection())
                {
                    conn.Open();
                    // ЗАПРОС: SELECT DISTINCT — производители для выпадающего списка
                    // АДАПТАЦИЯ: таблица item; столбец proizvoditel
                    string query = "SELECT DISTINCT proizvoditel FROM item ORDER BY proizvoditel";
                    using (var cmd = new NpgsqlCommand(query, conn))
                    using (var reader = cmd.ExecuteReader())
                        while (reader.Read())
                            cmbProducer.Items.Add(reader.GetString(0));
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show("Ошибка загрузки производителей: " + ex.Message, "Ошибка",
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private void LoadSuppliers()
        {
            cmbSupplier.Items.Clear();
            try
            {
                using (var conn = DatabaseHelper.GetConnection())
                {
                    conn.Open();
                    // ЗАПРОС: SELECT DISTINCT — поставщики для выпадающего списка
                    // АДАПТАЦИЯ: таблица item; столбец postavshik
                    string query = "SELECT DISTINCT postavshik FROM item ORDER BY postavshik";
                    using (var cmd = new NpgsqlCommand(query, conn))
                    using (var reader = cmd.ExecuteReader())
                        while (reader.Read())
                            cmbSupplier.Items.Add(reader.GetString(0));
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show("Ошибка загрузки поставщиков: " + ex.Message, "Ошибка",
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private void LoadNextId()
        {
            try
            {
                using (var conn = DatabaseHelper.GetConnection())
                {
                    conn.Open();
                    // ЗАПРОС: SELECT MAX+1 — вычисление следующего ID
                    // АДАПТАЦИЯ: таблица item; столбец id
                    string query = "SELECT COALESCE(MAX(id), 0) + 1 FROM item";
                    using (var cmd = new NpgsqlCommand(query, conn))
                        txtId.Text = cmd.ExecuteScalar().ToString();
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show("Ошибка: " + ex.Message, "Ошибка",
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private void LoadPlaceholderPhoto()
        {
            string placeholderPath = Path.Combine(Application.StartupPath, "images", "picture.png");
            if (File.Exists(placeholderPath))
                pbPhoto.Image = LoadImageSafely(placeholderPath);
        }

        private void LoadItemData()
        {
            try
            {
                using (var conn = DatabaseHelper.GetConnection())
                {
                    conn.Open();
                    // ЗАПРОС: SELECT — данные одного предмета по ID для заполнения формы
                    // АДАПТАЦИЯ: таблица item; столбцы id, item_name, category, discription,
                    //            proizvoditel, postavshik, price, measurement, item_count,
                    //            discount, photo, article
                    string query = "SELECT id, item_name, category, discription, proizvoditel, postavshik, price, measurement, item_count, discount, photo, article FROM item WHERE id = @id";
                    using (var cmd = new NpgsqlCommand(query, conn))
                    {
                        // ПАРАМЕТРЫ: ID редактируемого предмета
                        cmd.Parameters.AddWithValue("id", _itemId);
                        using (var reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                txtId.Text = reader.GetInt32(0).ToString();
                                txtName.Text = reader.GetString(1);
                                cmbCategory.Text = reader.GetString(2);
                                txtDescription.Text = reader.GetString(3);
                                // АДАПТАЦИЯ: производитель и поставщик — оба ComboBox
                                cmbProducer.Text = reader.GetString(4);
                                cmbSupplier.Text = reader.GetString(5);
                                numPrice.Value = reader.GetInt32(6);
                                txtMeasurement.Text = reader.GetString(7);
                                numCount.Value = reader.GetInt32(8);
                                numDiscount.Value = reader.GetInt32(9);
                                txtArticle.Text = reader.GetString(11);

                                string photoName = reader.GetString(10);
                                _oldPhotoPath = Path.Combine(Application.StartupPath, "images", photoName);
                                if (File.Exists(_oldPhotoPath))
                                    pbPhoto.Image = LoadImageSafely(_oldPhotoPath);
                                else
                                    LoadPlaceholderPhoto();
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show("Ошибка загрузки товара: " + ex.Message, "Ошибка",
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private void btnSelectPhoto_Click(object sender, EventArgs e)
        {
            using (var ofd = new OpenFileDialog())
            {
                ofd.Filter = "Изображения|*.jpg;*.jpeg;*.png;*.bmp";
                if (ofd.ShowDialog() == DialogResult.OK)
                {
                    _newPhotoPath = ofd.FileName;
                    pbPhoto.Image = LoadImageSafely(_newPhotoPath);
                }
            }
        }

        private void btnSave_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrWhiteSpace(txtName.Text))
            {
                MessageBox.Show("Введите наименование товара.", "Ошибка",
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
                return;
            }
            if (string.IsNullOrWhiteSpace(txtArticle.Text))
            {
                MessageBox.Show("Введите артикул товара.", "Ошибка",
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
                return;
            }
            if (cmbCategory.SelectedIndex < 0 && string.IsNullOrWhiteSpace(cmbCategory.Text))
            {
                MessageBox.Show("Выберите категорию товара.", "Ошибка",
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
                return;
            }
            // АДАПТАЦИЯ: производитель — выпадающий список
            if (cmbProducer.SelectedIndex < 0 && string.IsNullOrWhiteSpace(cmbProducer.Text))
            {
                MessageBox.Show("Выберите производителя.", "Ошибка",
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
                return;
            }
            if (cmbSupplier.SelectedIndex < 0 && string.IsNullOrWhiteSpace(cmbSupplier.Text))
            {
                MessageBox.Show("Выберите поставщика.", "Ошибка",
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
                return;
            }

            try
            {
                string photoFileName = "";
                if (!string.IsNullOrEmpty(_newPhotoPath))
                {
                    string ext = Path.GetExtension(_newPhotoPath);
                    photoFileName = $"{Guid.NewGuid()}{ext}";
                    string destPath = Path.Combine(Application.StartupPath, "images", photoFileName);

                    using (var original = LoadImageSafely(_newPhotoPath))
                    using (var resized = new Bitmap(original, new Size(300, 200)))
                        resized.Save(destPath);

                    this.Hide();
                    foreach (Form form in Application.OpenForms)
                    {
                        if (form is ItemsForm itemsForm)
                        {
                            itemsForm.DisposeAllCards();
                            break;
                        }
                    }

                    if (!string.IsNullOrEmpty(_oldPhotoPath) && File.Exists(_oldPhotoPath)
                        && !_oldPhotoPath.EndsWith("picture.png"))
                        File.Delete(_oldPhotoPath);
                }
                else
                {
                    photoFileName = _itemId == 0 ? "picture.png" : Path.GetFileName(_oldPhotoPath);
                }

                using (var conn = DatabaseHelper.GetConnection())
                {
                    conn.Open();
                    string query;

                    if (_itemId == 0)
                    {
                        // ЗАПРОС: INSERT — добавление нового предмета
                        // АДАПТАЦИЯ: таблица item; перечень столбцов и соответствующих @параметров
                        query = @"INSERT INTO item (item_name, category, discription, proizvoditel, postavshik, price, measurement, item_count, discount, photo, article)
                                  VALUES (@name, @category, @description, @producer, @supplier, @price, @measurement, @count, @discount, @photo, @article)";
                    }
                    else
                    {
                        // ЗАПРОС: UPDATE — обновление существующего предмета по ID
                        // АДАПТАЦИЯ: таблица item; пары столбец=@параметр
                        query = @"UPDATE item SET item_name=@name, category=@category, discription=@description, 
                                  proizvoditel=@producer, postavshik=@supplier, price=@price, 
                                  measurement=@measurement, item_count=@count, discount=@discount, photo=@photo, article=@article
                                  WHERE id=@id";
                    }

                    using (var cmd = new NpgsqlCommand(query, conn))
                    {
                        // ПАРАМЕТРЫ: значения из полей формы для столбцов предмета
                        // АДАПТАЦИЯ: producer из cmbProducer, supplier из cmbSupplier (оба ComboBox)
                        cmd.Parameters.AddWithValue("name", txtName.Text.Trim());
                        cmd.Parameters.AddWithValue("category", cmbCategory.Text.Trim());
                        cmd.Parameters.AddWithValue("description", txtDescription.Text.Trim());
                        cmd.Parameters.AddWithValue("producer", cmbProducer.Text.Trim());
                        cmd.Parameters.AddWithValue("supplier", cmbSupplier.Text.Trim());
                        cmd.Parameters.AddWithValue("price", (int)numPrice.Value);
                        cmd.Parameters.AddWithValue("measurement", txtMeasurement.Text.Trim());
                        cmd.Parameters.AddWithValue("count", (int)numCount.Value);
                        cmd.Parameters.AddWithValue("discount", (int)numDiscount.Value);
                        cmd.Parameters.AddWithValue("photo", photoFileName);
                        cmd.Parameters.AddWithValue("article", txtArticle.Text);
                        if (_itemId > 0)
                            cmd.Parameters.AddWithValue("id", _itemId);

                        cmd.ExecuteNonQuery();
                    }
                }

                MessageBox.Show(_itemId == 0 ? "Товар успешно добавлен!" : "Товар успешно обновлён!",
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

        private void btnBack_Click(object sender, EventArgs e)
        {
            this.Close();
        }

        private void btnDelete_Click(object sender, EventArgs e)
        {
            var confirm = MessageBox.Show(
                "Вы уверены, что хотите удалить этот товар? Это действие необратимо.",
                "Предупреждение",
                MessageBoxButtons.YesNo,
                MessageBoxIcon.Warning);

            if (confirm != DialogResult.Yes) return;

            try
            {
                using (var conn = DatabaseHelper.GetConnection())
                {
                    conn.Open();

                    // ЗАПРОС: SELECT COUNT — проверка наличия предмета в заказах перед удалением
                    // АДАПТАЦИЯ: связующая таблица order_items; столбец внешнего ключа item_id
                    string checkQuery = "SELECT COUNT(*) FROM order_items WHERE item_id = @id";
                    using (var cmd = new NpgsqlCommand(checkQuery, conn))
                    {
                        cmd.Parameters.AddWithValue("id", _itemId);
                        int count = Convert.ToInt32(cmd.ExecuteScalar());
                        if (count > 0)
                        {
                            MessageBox.Show(
                                "Невозможно удалить товар, так как он присутствует в одном или нескольких заказах.",
                                "Ошибка", MessageBoxButtons.OK, MessageBoxIcon.Error);
                            return;
                        }
                    }

                    // ЗАПРОС: DELETE — удаление предмета по ID
                    // АДАПТАЦИЯ: таблица item; столбец id
                    string deleteQuery = "DELETE FROM item WHERE id = @id";
                    using (var cmd = new NpgsqlCommand(deleteQuery, conn))
                    {
                        cmd.Parameters.AddWithValue("id", _itemId);
                        cmd.ExecuteNonQuery();
                    }

                    this.Hide();
                    foreach (Form form in Application.OpenForms)
                    {
                        if (form is ItemsForm itemsForm)
                        {
                            itemsForm.DisposeAllCards();
                            break;
                        }
                    }

                    if (!string.IsNullOrEmpty(_oldPhotoPath) && File.Exists(_oldPhotoPath)
                        && !_oldPhotoPath.EndsWith("picture.png"))
                        File.Delete(_oldPhotoPath);
                }

                MessageBox.Show("Товар успешно удалён.", "Информация",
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

        private Image LoadImageSafely(string path)
        {
            using (var fs = new FileStream(path, FileMode.Open, FileAccess.Read))
            {
                return Image.FromStream(fs);
            }
        }
    }
}
