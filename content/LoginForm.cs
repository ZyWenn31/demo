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
    public partial class LoginForm : Form
    {
        public LoginForm()
        {
            InitializeComponent();
        }

        private void btnLogin_Click(object sender, EventArgs e)
        {
            string login = txtLogin.Text.Trim();
            string password = txtPassword.Text.Trim();

            if (string.IsNullOrEmpty(login) || string.IsNullOrEmpty(password))
            {
                MessageBox.Show("Введите логин и пароль.", "Ошибка",
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
                return;
            }

            try
            {
                using (var conn = DatabaseHelper.GetConnection())
                {
                    conn.Open();

                    // ЗАПРОС: SELECT — проверка учётных данных пользователя
                    // АДАПТАЦИЯ: таблица users; столбцы id, full_name, user_role, login, user_password
                    string query = "SELECT id, full_name, user_role FROM users WHERE login = @login AND user_password = @password";
                    using (var cmd = new NpgsqlCommand(query, conn))
                    {
                        // ПАРАМЕТРЫ: логин и пароль из полей ввода
                        cmd.Parameters.AddWithValue("login", login);
                        cmd.Parameters.AddWithValue("password", password);

                        using (var reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                int userId = reader.GetInt32(0);
                                string fullName = reader.GetString(1);
                                string role = reader.GetString(2);

                                this.Hide();
                                var itemsForm = new ItemsForm(userId, fullName, role);
                                itemsForm.FormClosed += (s, args) => this.Close();
                                itemsForm.Show();
                            }
                            else
                            {
                                MessageBox.Show("Неверный логин или пароль.", "Ошибка",
                                    MessageBoxButtons.OK, MessageBoxIcon.Error);
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show("Ошибка подключения к базе данных: " + ex.Message, "Ошибка",
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private void btnGuest_Click(object sender, EventArgs e)
        {
            this.Hide();
            var itemsForm = new ItemsForm(0, "Гость", "Гость");
            itemsForm.FormClosed += (s, args) => this.Close();
            itemsForm.Show();
        }
    }
}
