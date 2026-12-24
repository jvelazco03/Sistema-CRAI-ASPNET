using Dominio.Dominio;
using System;
using System.Data;
using System.Data.SqlClient;
using System.Security.Cryptography;
using System.Text;

namespace DAO_Implement
{
    public class UsuarioDAO
    {
        private const int Iterations = 600000;
        private const string Prefix = "pbkdf2-sha256";
        public static string HashPassword(string password)
        {
            if (string.IsNullOrEmpty(password) || password.Length > 256) throw new ArgumentException("Clave no válida.");
            byte[] salt = new byte[16];
            using (var rng = RandomNumberGenerator.Create()) rng.GetBytes(salt);
            using (var kdf = new Rfc2898DeriveBytes(password, salt, Iterations, HashAlgorithmName.SHA256))
                return Prefix + "$" + Iterations + "$" + Convert.ToBase64String(salt) + "$" + Convert.ToBase64String(kdf.GetBytes(32));
        }

        public static bool VerifyPassword(string password, string encoded)
        {
            if (string.IsNullOrEmpty(password) || password.Length > 256 || string.IsNullOrEmpty(encoded)) return false;
            try
            {
                var parts = encoded.Split('$');
                int rounds;
                if (parts.Length != 4 || parts[0] != Prefix || !int.TryParse(parts[1], out rounds) || rounds != Iterations) return false;
                var salt = Convert.FromBase64String(parts[2]);
                var expected = Convert.FromBase64String(parts[3]);
                if (salt.Length != 16 || expected.Length != 32) return false;
                using (var kdf = new Rfc2898DeriveBytes(password, salt, rounds, HashAlgorithmName.SHA256))
                {
                    var actual = kdf.GetBytes(32);
                    int difference = 0;
                    for (int i = 0; i < actual.Length; i++) difference |= actual[i] ^ expected[i];
                    return difference == 0;
                }
            }
            catch (FormatException) { return false; }
        }

        private static string Stamp(string encoded, int roleId, string roleName)
        {
            using (var sha = SHA256.Create())
                return Convert.ToBase64String(sha.ComputeHash(Encoding.UTF8.GetBytes(encoded + "|" + roleId + "|" + roleName)));
        }

        public bool SessionIsCurrent(int userId, string login, string stamp)
        {
            if (string.IsNullOrEmpty(stamp) || string.IsNullOrEmpty(login)) return false;
            using (var cn = new SqlConnection(ConexionDAO.cn))
            using (var cmd = new SqlCommand("usp_validarUsuario", cn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.Add("@NombreUsuario", SqlDbType.VarChar, 50).Value = login;
                cn.Open();
                using (var reader = cmd.ExecuteReader())
                {
                    if (!reader.Read() || Convert.ToInt32(reader["IdUsuario"]) != userId) return false;
                    return string.Equals(stamp, Stamp(Convert.ToString(reader["Clave"]), Convert.ToInt32(reader["IdRol"]), Convert.ToString(reader["RolNombre"])), StringComparison.Ordinal);
                }
            }
        }

        public Usuario ValidarUsuario(string login, string password)
        {
            if (string.IsNullOrWhiteSpace(login) || login.Trim().Length > 50 || string.IsNullOrEmpty(password) || password.Length > 256) return null;
            using (var cn = new SqlConnection(ConexionDAO.cn))
            using (var cmd = new SqlCommand("usp_validarUsuario", cn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.Add("@NombreUsuario", SqlDbType.VarChar, 50).Value = login.Trim();
                cn.Open();
                using (var reader = cmd.ExecuteReader())
                {
                    if (!reader.Read() || !VerifyPassword(password, Convert.ToString(reader["Clave"]))) return null;
                    return new Usuario { IdUsuario = Convert.ToInt32(reader["IdUsuario"]),
                        NombreUsuario = Convert.ToString(reader["NombreUsuario"]), IdRol = Convert.ToInt32(reader["IdRol"]),
                        SecurityStamp = Stamp(Convert.ToString(reader["Clave"]), Convert.ToInt32(reader["IdRol"]), Convert.ToString(reader["RolNombre"])),
                        Rol = new Rol { Nombre = Convert.ToString(reader["RolNombre"]) } };
                }
            }
        }
    }
}
