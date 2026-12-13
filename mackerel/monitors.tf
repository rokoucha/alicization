resource "mackerel_monitor" "connectivity" {
  name = "connectivity"
  connectivity {}
}

resource "mackerel_monitor" "materia_crashloopbackoff" {
  name = "Materia CrashLoopBackOff"
  query {
    query    = "sum(kube_pod_container_status_waiting_reason{reason=\"CrashLoopBackOff\"} or vector(0))"
    legend   = "CrashLoopBackOff pods"
    operator = ">"
    critical = "0"
  }
}

resource "mackerel_monitor" "materia_imagepull_error" {
  name = "Materia ImagePullエラー"
  query {
    query    = "sum(kube_pod_container_status_waiting_reason{reason=~\"ImagePullBackOff|ErrImagePull\"} or vector(0))"
    legend   = "ImagePull error pods"
    operator = ">"
    critical = "0"
  }
}

# Tempo polls every 5m. A failed tenant poll can still advance the poll count.
resource "mackerel_monitor" "materia_tempo_blocklist" {
  name = "Materia Tempo blocklist"
  query {
    # Mackerel stores the query on one line. A newline here would replace the monitor on every apply.
    query = join(" + ", [
      "(sum(increase({__name__=~\"tempodb_blocklist_tenant_index_errors(_total)?\"}[15m])) or vector(0))",
      "((vector(1) unless (sum(increase(tempodb_blocklist_polls[15m])) > 0)) or vector(0))",
    ])
    legend   = "Tempo index errors or stalled polling"
    operator = ">"
    critical = "0"
  }
}

# A layer is briefly "warning" while each plan starts, so look at most of the last 15m.
resource "mackerel_monitor" "materia_burrito_drift" {
  name = "Burrito {{layer_name}} の差分"
  query {
    query = join(" ", [
      "(sum by (layer_name) (count_over_time(burrito_terraform_layer_status{status=~\"warning|error\"}[15m]))",
      "or sum by (layer_name) (count_over_time(burrito_terraform_layer_status[15m])) * 0)",
      "/ sum by (layer_name) (count_over_time(burrito_terraform_layer_status[15m]))",
    ])
    legend   = "{{layer_name}}"
    operator = ">"
    critical = "0.5"
  }
}

locals {
  # Our collector keeps its own namespace label and renames the metric's to exported_namespace.
  burrito_stack = "exported_namespace=~\"burrito-.+\", exported_namespace!=\"burrito-system\""
}

# Burrito tries a run 4 times, or 3 if it first had to wait for another stack, and keeps the pods of the latest run only.
# Its own layer status stays "success" when a plan fails after an earlier success.
resource "mackerel_monitor" "materia_burrito_failure" {
  name = "{{exported_namespace}} の plan 失敗"
  query {
    query    = "sum by (exported_namespace) (kube_pod_status_phase{${local.burrito_stack}, phase=\"Failed\"})"
    legend   = "{{exported_namespace}}"
    operator = ">"
    critical = "2"
  }
}

# Either Burrito has not reported the stack for 15m, or a runner pod has been pending for 10m, as with a missing Secret.
resource "mackerel_monitor" "materia_burrito_stalled" {
  name = "{{exported_namespace}} の plan 停止"
  query {
    query = join(" or ", [
      "(sum by (exported_namespace) (kube_namespace_status_phase{${local.burrito_stack}, phase=\"Active\"}) unless sum by (exported_namespace) (count_over_time(burrito_terraform_layer_status[15m])))",
      "(sum by (exported_namespace) (kube_pod_status_phase{${local.burrito_stack}, phase=\"Pending\"} * (kube_pod_status_phase{${local.burrito_stack}, phase=\"Pending\"} offset 10m)) > 0)",
      "sum by (exported_namespace) (kube_namespace_status_phase{${local.burrito_stack}, phase=\"Active\"}) * 0",
    ])
    legend   = "{{exported_namespace}}"
    operator = ">"
    critical = "0"
  }
}
