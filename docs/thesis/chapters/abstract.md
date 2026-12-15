How to migrate as many services as possible to own resources, minimizing the loss of money in the process, keeping the availability, data durability and access control while controlling everything with code?
The purpose of this thesis is to migrate to self-hosted services responsible for game servers, DNS, photo and file storage and similar, while using external services only as an enhancement for self-managed services.
All of this was achieved using Kubernetes, the Talos Linux operating system, Terraform and Argo CD.
Results show over 99.8% availability, successful data sample recovery from backups and cost comparable to subscriptions. During operation, no unexpected state drift was found related to this implementation and data access is in line with the administrator's intention and rules.
A stable and declarative system was created, restoring the ownership of the data, even though the biggest limitation is a single physical machine.
