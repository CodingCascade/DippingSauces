# Build a trusted SQL Server connection string from individual fields.
# Never print the password, connection string, or raw exception messages.
function New-DohFloSqlConnectionString {
    [CmdletBinding()]
    param([Parameter(Mandatory = $true)][string]$SqlPassword)

    Add-Type -AssemblyName System.Data
    $builder = New-Object System.Data.SqlClient.SqlConnectionStringBuilder
    $items = @(
        @{ Name = 'Data Source'; Value = 'sql5111.site4now.net' },
        @{ Name = 'Initial Catalog'; Value = 'db_ad104c_dohflo' },
        @{ Name = 'User ID'; Value = 'db_ad104c_dohflo_admin' },
        @{ Name = 'Password'; Value = $SqlPassword },
        @{ Name = 'Integrated Security'; Value = $false },
        @{ Name = 'Encrypt'; Value = $true },
        @{ Name = 'TrustServerCertificate'; Value = $true },
        @{ Name = 'Connect Timeout'; Value = 20 }
    )

    foreach ($item in $items) {
        try {
            $builder[$item.Name] = $item.Value
        }
        catch {
            # Field name is fixed in source, not derived from any secret.
            $safeName = $item.Name
            $safeType = $_.Exception.GetType().Name
            throw "DohFlo SQL setting failed: $safeName ($safeType)"
        }
    }

    # Call the CLR getter explicitly. PowerShell can treat members of this
    # dictionary-like builder as connection-string keys.
    return $builder.get_ConnectionString()
}
