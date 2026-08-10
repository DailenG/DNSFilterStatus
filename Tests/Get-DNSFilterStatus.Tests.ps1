Describe 'Get-DNSFilterStatus' {

    BeforeAll {
        $modulePath = Join-Path (Join-Path $PSScriptRoot '..') 'DNSFilterStatus.psd1'
        Import-Module $modulePath -Force -ErrorAction Stop

        $script:tempDir = Join-Path ([System.IO.Path]::GetTempPath()) ([System.Guid]::NewGuid().ToString())
        New-Item -ItemType Directory -Path $script:tempDir -Force | Out-Null
    }

    AfterAll {
        Remove-Module DNSFilterStatus -Force -ErrorAction SilentlyContinue
        Remove-Item -Path $script:tempDir -Recurse -Force -ErrorAction SilentlyContinue
    }

    Context 'When a real-world config file is present' {

        BeforeAll {
            $script:configPath = Join-Path $script:tempDir 'appsettings.json'
            @'
{
  "Registration": { "IsRegistered": true, "SiteId": 3640669 },
  "LoopbackProxy": {
    "LocalResolvers": [
      "192.168.100.5",
      "192.168.100.10"
    ]
  }
}
'@ | Set-Content -Path $script:configPath -Encoding UTF8

            $script:result = Get-DNSFilterStatus -ConfigPath $script:configPath
        }

        It 'reports Installed as true' {
            $script:result.Installed | Should -Be $true
        }

        It 'returns the resolvers from LoopbackProxy.LocalResolvers' {
            $script:result.DNSServers | Should -Be @('192.168.100.5', '192.168.100.10')
        }

        It 'reports the config path that was read' {
            $script:result.ConfigPath | Should -Be $script:configPath
        }
    }

    Context 'When the config file has no LoopbackProxy section' {

        BeforeAll {
            $script:emptyConfigPath = Join-Path $script:tempDir 'appsettings.empty.json'
            '{ "Registration": { "IsRegistered": true } }' | Set-Content -Path $script:emptyConfigPath -Encoding UTF8

            $script:result = Get-DNSFilterStatus -ConfigPath $script:emptyConfigPath -WarningAction SilentlyContinue
        }

        It 'still reports Installed as true' {
            $script:result.Installed | Should -Be $true
        }

        It 'returns an empty DNSServers list' {
            $script:result.DNSServers.Count | Should -Be 0
        }
    }

    Context 'When the config file does not exist' {

        BeforeAll {
            $script:missingPath = Join-Path $script:tempDir 'does-not-exist.json'
            $script:result = Get-DNSFilterStatus -ConfigPath $script:missingPath -WarningAction SilentlyContinue
        }

        It 'reports Installed as false' {
            $script:result.Installed | Should -Be $false
        }

        It 'returns an empty DNSServers list' {
            $script:result.DNSServers.Count | Should -Be 0
        }

        It 'reports a null ConfigPath' {
            $script:result.ConfigPath | Should -BeNullOrEmpty
        }
    }

    Context 'Output shape' {

        BeforeAll {
            $script:result = Get-DNSFilterStatus -ConfigPath (Join-Path $script:tempDir 'does-not-exist.json') -WarningAction SilentlyContinue
        }

        It 'has the expected properties' {
            $script:result.PSObject.Properties.Name | Should -Contain 'Installed'
            $script:result.PSObject.Properties.Name | Should -Contain 'DNSServers'
            $script:result.PSObject.Properties.Name | Should -Contain 'ConfigPath'
        }
    }
}
