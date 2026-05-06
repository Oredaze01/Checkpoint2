# Q.5.7

Function Random-Password
{
    param ([Int]$Length = 8)
    
    $Punc = 46..46
    $Digits = 48..57
    $Letters = 65..90 + 97..122

    $Password = Get-Random -Count $Length -Input ($Punc + $Digits + $Letters) |`
        ForEach -begin { $aa = $null } -process {$aa += [char]$_} -end {$aa}
    Return $Password.ToString()
}

Function ManageAccentsAndCapitalLetters
{
    param ([String]$String)
    
    $StringWithoutAccent = $String -replace '[éèêë]', 'e' -replace '[àâä]', 'a' -replace '[îï]', 'i' -replace '[ôö]', 'o' -replace '[ùûü]', 'u'
    $StringWithoutAccentAndCapitalLetters = $StringWithoutAccent.ToLower()
    $StringWithoutAccentAndCapitalLetters
}

$Path = "C:\Scripts"
$CsvFile = "$Path\Users.csv"
$LogFile = "$Path\Log.log"

# Q.5.3 Ne pas prendre en compte le premier utilisateur du fichier CSV 
    
# Q.5.5
$Users = Import-Csv -Path $CsvFile -Delimiter ";" `
    -Header "prenom","nom","societe","fonction","service","description","mail","mobile","scriptPath","telephoneNumber" `
    -Encoding UTF8  | Select-Object -Skip 2

foreach ($User in $Users)
{
    $Prenom = ManageAccentsAndCapitalLetters -String $User.prenom
    $Nom = ManageAccentsAndCapitalLetters -String $User.Nom
    $Name = "$Prenom.$Nom"
    If (-not(Get-LocalUser -Name "$Prenom.$Nom" -ErrorAction SilentlyContinue))
    {
        $Pass = Random-Password
        $Password = (ConvertTo-secureString $Pass -AsPlainText -Force)
        $Description = "$($User.Description) - $($User.Fonction)"
        # Q.5.4 Importer le champ description
        $Description = "$($User.Description) - $($User.Fonction)"
        # Q.5.11
        $UserInfo = @{
            Name                 = "$Prenom.$Nom"
            FullName             = "$Prenom.$Nom"
            Password             = $Password
            AccountNeverExpires  = $True
            PasswordNeverExpires = $True
        }

        New-LocalUser @UserInfo
        # Q.5.10 Ajout des utilisateurs dans le groupe des utilisateurs locaux
        Add-LocalGroupMember -Group "Utilisateur" -Member "$Prenom.$Nom"
        # Q.5.6 Afficher message de création de compte utilisateur en vert 
        Write-Host "L'utilisateur $Prenom.$Nom a été crée" -ForegroundColor Green
    }
    # Q.5.9 Afficher que le compte utilisateur existe deja en rouge
    Else
    {
         Write-Host "L'utilisateur $Prenom.$Nom existe déjà" -ForegroundColor Red
    }
