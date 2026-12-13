# Kubernetes engineer screenshare • kubectl field guide

## First 90 seconds

If asked “Is the application healthy?”, start here. Examples use Bash or WSL. Replace the example names with names from the cluster. Each inspection command can run independently.

```bash
kubectl config current-context                     # Confirm the target cluster context.
kubectl get namespaces                             # Identify the application's namespace.
NS=default                                         # Change to the namespace given in the exercise.
kubectl get deploy,sts,ds -n "$NS"                  # Compare desired, ready and available replicas.
kubectl get pods -n "$NS" -o wide                   # Check readiness, restarts, age and node placement.
kubectl get events -n "$NS" --sort-by=.metadata.creationTimestamp  # Scan the latest rows for clues.
```

**Read the output aloud.** “The Deployment wants three replicas and two are ready. I’ll inspect the third Pod to see whether scheduling, startup or readiness is blocking it.” A Pod can show `Running` and `0/1` ready. Event rows can aggregate repeated occurrences, so check the event age and count as well.

## Inspect one failing Pod

```bash
POD=web-abc-123                                    # Copy the actual Pod name from get pods.
kubectl describe pod "$POD" -n "$NS"                # Read State, Last State, Conditions and Events.
kubectl get pod "$POD" -n "$NS" -o jsonpath='{.spec.containers[*].name}{"\n"}'
CONTAINER=web                                      # Choose the relevant container from the output.
kubectl logs "$POD" -n "$NS" -c "$CONTAINER" --tail=80         # Recent application output.
kubectl logs "$POD" -n "$NS" -c "$CONTAINER" --previous        # Output from its last terminated instance.
kubectl logs "$POD" -n "$NS" -c "$CONTAINER" -f --since=2m     # Follow new output. Ctrl+C stops following.
```

| What you see | What to check next |
|---|---|
| Pending | In Pod events, read the reason for FailedScheduling. Check resource requests, taints, affinity or an unbound volume claim according to the message. |
| ImagePullBackOff | Read the pull error in Events. An unknown tag, denied registry access and a registry connection timeout need different fixes. |
| CrashLoopBackOff | Read previous logs and Last State. If the reason is OOMKilled, compare the container memory limit with usage history. |
| Running, 0/1 ready | Inspect readiness probe failures and application logs. Confirm the process serves the configured port and path. |
| Init container failing | Find its name and state in describe, then use logs with -c and that init container name. |
| Several failures on one node | Use the NODE column from wide output. Inspect that node's conditions, pressure and events. |

## Everyday checks

| Question | Command | What to look for |
|---|---|---|
| Which contexts can I use? | `kubectl config get-contexts` | The asterisk marks the active context. |
| May I read Pod logs here? | `kubectl auth can-i get pods --subresource=log -n "$NS"` | Checks the current identity's permission for this operation. |
| Are nodes healthy? | `kubectl get nodes -o wide` | Check Ready status, version and node distribution. Cluster-level access may be required. |
| Why is a node unhealthy? | `kubectl describe node NODE_NAME` | Inspect Conditions, taints, allocated requests and Events. |
| Which Pods belong to this app? | `kubectl get pods -n "$NS" --show-labels` | Identify a real label, then filter with `kubectl get pods -n "$NS" -l app=web` if it matches. |
| Are Pods recovering? | `kubectl get pods -n "$NS" -w` | Watch readiness and restarts after a change. Ctrl+C ends the watch. |
| How much CPU and memory are in use? | `kubectl top pod -n "$NS" --containers` | Recent usage per container. Use `kubectl top nodes` for node totals. Both require the resource metrics API. |
| Is autoscaling active? | `kubectl get hpa -n "$NS"` | Compare current metrics with targets and inspect minimum, maximum and current replicas. |
| Is storage bound? | `kubectl get pvc -n "$NS"` | For a Pending claim, use `kubectl describe pvc CLAIM_NAME -n "$NS"` and read provisioning events. |
| Did the scheduled job run? | `kubectl get cronjobs,jobs -n "$NS"` | Check last schedule and Job completions. Use `kubectl logs job/JOB_NAME -n "$NS"` for a single-Pod Job. |
| What fields can I set? | `kubectl explain deployment.spec.strategy` | Read the field definition from the cluster schema. Use `kubectl api-resources` to discover supported kinds and short names. |

## Service exists, but the application is unreachable

```bash
kubectl get svc,ingress -n "$NS"                    # Identify the Service and any Ingress route.
SVC=web                                            # Replace with the actual Service name.
kubectl describe svc "$SVC" -n "$NS"                # Read selector, Service port and targetPort.
kubectl get pods -n "$NS" --show-labels             # Compare actual Pod labels with the selector.
kubectl get endpointslices -n "$NS" -l "kubernetes.io/service-name=$SVC" -o yaml
                                                   # Inspect addresses, ports and conditions.ready.
kubectl describe ingress INGRESS_NAME -n "$NS"      # Verify host, path, backend Service and port.
kubectl get networkpolicy -n "$NS"                  # Identify policies selecting the client or server Pods.
```

**Choose the next check from the evidence.** For a selector-based Service with no endpoints, check selector and namespace. If endpoints exist but are unready, check Pod readiness. If endpoints are ready, test from the affected client Pod. For an HTTP Service, the command below assumes the client image includes curl. Replace CLIENT_POD and the port with real values.

```bash
kubectl exec -n "$NS" CLIENT_POD -- curl -sv --max-time 5 "http://$SVC:80/"
```

For a local application check, run `kubectl port-forward -n "$NS" svc/"$SVC" 8080:80` and open http://localhost:8080. Use the actual Service port on the right. This reaches a selected Pod through the API server. A successful response leaves the normal Service, DNS and ingress traffic paths to be checked separately.

## Deploy, change and verify

These examples change cluster state where indicated. Substitute the actual Deployment, container and image. Use the exercise namespace.

| Operation | Command | How to interpret it |
|---|---|---|
| Generate a starter manifest locally | `kubectl create deployment web --image=nginx:alpine --dry-run=client -o yaml > web.yaml` | Writes a local file you can edit before applying. |
| Validate against the cluster | `kubectl apply --dry-run=server -n "$NS" -f web.yaml` | Exercises server validation and admission without persisting the object. |
| Preview the change | `kubectl diff -n "$NS" -f web.yaml` | Exit 0 means no diff, 1 means differences, greater than 1 indicates an error. |
| Apply the manifest | `kubectl apply -n "$NS" -f web.yaml` | Creates or updates the resources in the file. |
| Change the image | `kubectl set image deployment/web web=nginx:stable-alpine -n "$NS"` | The name before the equals sign must match the container name. A Pod template change triggers a rollout. |
| Watch the rollout | `kubectl rollout status deployment/web -n "$NS" --timeout=90s` | If it times out, inspect the new Pods and their events. |
| Inspect revisions | `kubectl rollout history deployment/web -n "$NS"` | Identify the revision you intend to restore. |
| Roll back | `kubectl rollout undo deployment/web -n "$NS" --to-revision=2` | Restores the recorded Pod template from an existing revision. Verify with rollout status. |
| Scale replicas | `kubectl scale deployment/web --replicas=3 -n "$NS"` | Check ready replicas afterwards. An HPA may adjust the count again. |
| Restart through the controller | `kubectl rollout restart deployment/web -n "$NS"` | Starts a new rollout. Watch status and readiness as replacement Pods come up. |

If GitOps manages the workload, make the lasting change in its source repository so reconciliation preserves it.

## Node maintenance

| Step | Command | What it does |
|---|---|---|
| Check impact | `kubectl get pods -A --field-selector spec.nodeName=NODE_NAME -o wide` | Lists workloads on the node. Check disruption budgets with `kubectl get pdb -A` and confirm spare capacity. |
| Stop new scheduling | `kubectl cordon NODE_NAME` | Marks the node unschedulable. Existing Pods continue running. |
| Evict eligible Pods | `kubectl drain NODE_NAME --ignore-daemonsets` | Cordons the node and attempts eviction. If blocked, read the reason before proceeding. |
| Return to service | `kubectl uncordon NODE_NAME` | Allows normal scheduling again. Verify Ready status with `kubectl get nodes`. |

**Screenshare rehearsal:** Pick one failing Pod. Explain what you observe, which command will distinguish the likely causes, and how you would verify recovery. For example, after fixing a bad image tag, watch the rollout, check ready replicas and repeat the original application request.

[Official kubectl quick reference](https://kubernetes.io/docs/reference/kubectl/quick-reference/) · [kubectl command reference](https://kubernetes.io/docs/reference/generated/kubectl/kubectl-commands)
