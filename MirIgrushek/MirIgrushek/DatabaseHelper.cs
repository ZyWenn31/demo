using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using Npgsql;

namespace MebelOrg
{
    internal class DatabaseHelper
    {
        // ПОДКЛЮЧЕНИЕ К БД: заменить Database, Username, Password под свою базу
        private static readonly string connectionString =
            "Host=localhost;Port=5432;Database=MebelOrgDemo;Username=postgres;Password=postgres";

        public static NpgsqlConnection GetConnection()
        {
            return new NpgsqlConnection(connectionString);
        }
    }
}
