terraform {
    required_providers {
        cloudstack = {
            source  = "cloudstack/cloudstack"
            version = "~> 0.5.0"
        }
    }
    required_version = ">= 1.0"
}

provider "cloudstack" {
    api_url    = "https://dku.kloud.zone/client/api"
    api_key    = "oSKlw2onI90ZwRGgqga-jZgZxw9wFc1LajgI_dXvzSQLT2FRgbLIvV7Ih098KkmDiwB_rTfUiebujwnUCtUb8w"
    secret_key = "t7j6sGo7Yl5YndOFBm5zo-cha_UGd0ljk39FaYFMqhczr8NQdMLV--fPb3F1N--_Twqs_WeiFDgCKII0w1Dg7w"
}
