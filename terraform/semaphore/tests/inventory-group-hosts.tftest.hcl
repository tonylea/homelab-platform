variables {
  group          = "example_cluster"
  inventory_yaml = <<-YAML
    all:
      hosts:
        node-c.example.invalid:
        node-d.example.invalid:

    example_cluster:
      hosts:
        node-b.example.invalid:
      children:
        example_masters:
          hosts:
            node-a.example.invalid:
        example_workers:
          hosts:
            node-b.example.invalid:
            node-c.example.invalid:

    unrelated:
      hosts:
        node-d.example.invalid:
  YAML
}

run "short_names_are_the_sorted_hosts_of_the_group_and_its_children_up_to_the_first_dot" {
  command = plan

  module {
    source = "./modules/inventory-group-hosts"
  }

  assert {
    condition     = output.short_names == tolist(["node-a", "node-b", "node-c"])
    error_message = "the group's own hosts and its children's hosts must be listed once each, by short name, sorted"
  }
}

run "a_group_that_is_missing_is_rejected" {
  command = plan

  module {
    source = "./modules/inventory-group-hosts"
  }

  variables {
    group = "absent_group"
  }

  expect_failures = [output.short_names]
}

run "a_child_with_children_of_its_own_is_rejected" {
  command = plan

  module {
    source = "./modules/inventory-group-hosts"
  }

  variables {
    inventory_yaml = <<-YAML
      example_cluster:
        children:
          example_nested:
            children:
              example_leaf:
                hosts:
                  node-a.example.invalid:
    YAML
  }

  expect_failures = [output.short_names]
}

run "a_group_without_hosts_is_rejected" {
  command = plan

  module {
    source = "./modules/inventory-group-hosts"
  }

  variables {
    inventory_yaml = <<-YAML
      example_cluster:
        children:
          example_empty:
    YAML
  }

  expect_failures = [output.short_names]
}

run "two_hosts_sharing_a_short_name_are_rejected" {
  command = plan

  module {
    source = "./modules/inventory-group-hosts"
  }

  variables {
    inventory_yaml = <<-YAML
      example_cluster:
        hosts:
          node-a.example.invalid:
          node-a.other.example.invalid:
    YAML
  }

  expect_failures = [output.short_names]
}
