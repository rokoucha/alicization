resource "mackerel_channel" "discord" {
  name = "Discord"
  slack {
    enabled_graph_image = true
    events = [
      "alert"
    ]
    # Discord accepts Slack messages only on this path.
    url = "${var.WATCHDOGS_WEBHOOK_URL}/slack"
  }
}
