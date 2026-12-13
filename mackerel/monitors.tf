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
