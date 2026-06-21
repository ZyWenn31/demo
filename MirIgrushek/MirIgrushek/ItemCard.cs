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
    public partial class ItemCard : UserControl
    {
        public int ItemId { get; set; }

        public ItemCard()
        {
            InitializeComponent();
            this.BackColor = Color.White;
            this.Margin = new Padding(5);
            this.BorderStyle = BorderStyle.FixedSingle;
        }

        public void DisposeImage()
        {
            if (pictureBox1.Image != null)
            {
                pictureBox1.Image.Dispose();
                pictureBox1.Image = null;
            }
        }

        public void SetData(int itemId, string category, string itemName, string description,
            string producer, string supplier, int price, string measurement,
            int itemCount, int discount, Image photo)
        {
            pictureBox1.Image = photo;
            ItemId = itemId;

            foreach (Control ctrl in this.Controls)
                ctrl.Click += (s, e) => this.OnClick(e);

            lblCategoryName.Font = new Font("Calibri", 9, FontStyle.Bold);
            lblCategoryName.Text = $"{category} | {itemName}";

            lblDescription.Text = $"Описание: {description}";
            lblProducer.Text = $"Производитель: {producer}";
            lblSupplier.Text = $"Поставщик: {supplier}";
            lblMeasurement.Text = $"Единица измерения: {measurement}";
            lblCount.Text = $"Количество на складе: {itemCount}";
            lblDiscount.Text = $"{discount}%";

            if (discount > 0)
            {
                int discountedPrice = (int)(price * (1 - discount / 100.0));
                lblPrice.Text = $"Цена: {price} р.";
                lblPrice.ForeColor = Color.Red;
                lblPrice.Font = new Font("Calibri", 9, FontStyle.Strikeout);

                lblDiscountedPrice.Text = $"{discountedPrice} р.";
                lblDiscountedPrice.ForeColor = Color.Black;
                lblDiscountedPrice.Visible = true;
            }
            else
            {
                lblPrice.Text = $"Цена: {price} р.";
                lblPrice.ForeColor = Color.Black;
                lblPrice.Font = new Font("Calibri", 9, FontStyle.Regular);
                lblDiscountedPrice.Visible = false;
            }

            // Нет на складе → серый; скидка > 15% → #008080; иначе белый
            if (itemCount == 0)
                this.BackColor = Color.Gray;
            else if (discount > 15)
                this.BackColor = ColorTranslator.FromHtml("#008080");
            else
                this.BackColor = Color.White;
        }
    }
}
