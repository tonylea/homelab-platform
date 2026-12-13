{{- define "repo-poller.cronjob" -}}
{{- $root := .root }}
apiVersion: batch/v1
kind: CronJob
metadata:
  name: repo-poller-{{ .mode }}
  namespace: {{ $root.Release.Namespace }}
spec:
  schedule: {{ $root.Values.schedule | quote }}
  concurrencyPolicy: Forbid
  startingDeadlineSeconds: 30
  successfulJobsHistoryLimit: 1
  failedJobsHistoryLimit: 3
  jobTemplate:
    spec:
      activeDeadlineSeconds: 50
      backoffLimit: 0
      ttlSecondsAfterFinished: 600
      template:
        spec:
          restartPolicy: Never
          automountServiceAccountToken: false
          securityContext:
            runAsNonRoot: true
            runAsUser: 65532
            runAsGroup: 65532
            seccompProfile:
              type: RuntimeDefault
          nodeSelector:
            {{- toYaml $root.Values.nodeSelector | nindent 12 }}
          containers:
            - name: repo-poller
              image: "{{ $root.Values.image.repository }}:{{ $root.Values.image.tag }}"
              args:
                - {{ .mode }}
              env:
                {{- .env | nindent 16 }}
              resources:
                {{- toYaml $root.Values.resources | nindent 16 }}
              securityContext:
                readOnlyRootFilesystem: true
                allowPrivilegeEscalation: false
                capabilities:
                  drop:
                    - ALL
{{- end }}
