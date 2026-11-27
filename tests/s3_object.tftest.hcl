# Mocked aws_partition returns a random string; ARNs need the real value.
mock_provider "aws" {
  mock_data "aws_partition" {
    defaults = { partition = "aws" }
  }
}

variables {
  env               = "G3Ng"
  userDefinedString = "app-1a/config/settings.txt"
  tags              = { environment = "test" }
  s3_object = {
    bucket  = "g3ng-config-8d1f2c70"
    content = "mode=dhcp\n"
  }
}

run "the_object_is_made_in_the_bucket_with_its_content_and_env_slash_user_defined_string_as_key" {
  command = plan

  assert {
    condition     = aws_s3_object.this.bucket == "g3ng-config-8d1f2c70" && aws_s3_object.this.key == "G3Ng/app-1a/config/settings.txt" && aws_s3_object.this.content == "mode=dhcp\n"
    error_message = "The object goes to its bucket, under <env>/<userDefinedString>, with the content given"
  }
  assert {
    condition     = aws_s3_object.this.tags["module"] == "terraform-aws-caf-s3_object" && aws_s3_object.this.tags["environment"] == "test"
    error_message = "The tags are the ones passed, the object's own and the module tag"
  }
}

run "a_key_overrides_the_derived_key_and_keeps_its_case" {
  command = plan

  variables {
    s3_object = {
      bucket = "g3ng-config-8d1f2c70"
      key    = "App-1a/Config/settings.xml"
    }
  }

  assert {
    condition     = aws_s3_object.this.key == "App-1a/Config/settings.xml"
    error_message = "s3_object.key is the whole key, case kept"
  }
}

run "a_key_ending_in_a_slash_with_no_body_is_an_empty_folder" {
  command = plan

  variables {
    userDefinedString = "app-1a/content/"
    s3_object         = { bucket = "g3ng-config-8d1f2c70" }
  }

  assert {
    condition     = aws_s3_object.this.key == "G3Ng/app-1a/content/" && aws_s3_object.this.content == null && aws_s3_object.this.content_base64 == null && aws_s3_object.this.source == null
    error_message = "With no content, content_base64 or source the object is empty"
  }
}

run "content_base64_and_the_other_arguments_reach_the_resource" {
  command = plan

  variables {
    s3_object = {
      bucket                 = "g3ng-config-8d1f2c70"
      content_base64         = "dHlwZT1kaGNwLWNsaWVudAo="
      content_type           = "text/plain"
      cache_control          = "no-store"
      metadata               = { owner = "security" }
      storage_class          = "STANDARD_IA"
      server_side_encryption = "AES256"
      force_destroy          = true
      tags                   = { purpose = "config" }
    }
  }

  assert {
    condition     = aws_s3_object.this.content_base64 == "dHlwZT1kaGNwLWNsaWVudAo=" && aws_s3_object.this.content_type == "text/plain" && aws_s3_object.this.cache_control == "no-store" && aws_s3_object.this.metadata["owner"] == "security"
    error_message = "The body and its headers are passed through"
  }
  assert {
    condition     = aws_s3_object.this.storage_class == "STANDARD_IA" && aws_s3_object.this.server_side_encryption == "AES256" && aws_s3_object.this.force_destroy == true && aws_s3_object.this.tags["purpose"] == "config"
    error_message = "The storage class, the encryption, force_destroy and the object's own tags are passed through"
  }
}

run "a_source_file_is_passed_through" {
  command = plan

  variables {
    s3_object = {
      bucket      = "g3ng-config-8d1f2c70"
      source      = "tests/s3_object.tftest.hcl"
      source_hash = "abc"
    }
  }

  assert {
    condition     = aws_s3_object.this.source == "tests/s3_object.tftest.hcl" && aws_s3_object.this.source_hash == "abc"
    error_message = "source and source_hash are passed through"
  }
}

run "a_missing_bucket_is_rejected" {
  command = plan

  variables {
    s3_object = { content = "x" }
  }

  expect_failures = [aws_s3_object.this]
}

run "two_bodies_are_rejected" {
  command = plan

  variables {
    s3_object = { bucket = "g3ng-config-8d1f2c70", content = "x", content_base64 = "eA==" }
  }

  expect_failures = [aws_s3_object.this]
}

run "a_key_that_begins_with_a_slash_is_rejected" {
  command = plan

  variables {
    s3_object = { bucket = "g3ng-config-8d1f2c70", key = "/app-1a/config/settings.xml" }
  }

  expect_failures = [aws_s3_object.this]
}

run "an_empty_key_is_rejected" {
  command = plan

  variables {
    s3_object = { bucket = "g3ng-config-8d1f2c70", key = "" }
  }

  expect_failures = [aws_s3_object.this]
}

# The limit is 1024 bytes of UTF-8: 512 two-byte characters fit, and one more byte does not.
run "a_key_of_1024_bytes_is_accepted" {
  command = plan

  variables {
    s3_object = { bucket = "g3ng-config-8d1f2c70", key = join("", [for i in range(512) : "é"]) }
  }

  assert {
    condition     = local.key-bytes == 1024
    error_message = "512 two-byte characters are 1024 bytes"
  }
}

run "a_key_of_1025_bytes_is_rejected" {
  command = plan

  variables {
    s3_object = { bucket = "g3ng-config-8d1f2c70", key = "${join("", [for i in range(512) : "é"])}a" }
  }

  expect_failures = [aws_s3_object.this]
}

run "a_key_of_1024_single_byte_characters_is_accepted" {
  command = plan

  variables {
    s3_object = { bucket = "g3ng-config-8d1f2c70", key = join("", [for i in range(1024) : "a"]) }
  }

  assert {
    condition     = local.key-bytes == 1024
    error_message = "1024 one-byte characters are 1024 bytes"
  }
}
