How can one migrate as many services as possible to one's own resources, minimizing costs, keeping availability, data durability and access control while improving privacy, controlling everything with code?
The purpose of this thesis is to migrate to self-hosted services responsible for, among others, game servers, DNS, and photo and file storage.
All of this was achieved using Kubernetes, the Talos Linux operating system, Terraform and Argo CD.
Results show over 99.8% availability, successful data sample recovery from backups and cost comparable to subscriptions. During operation, no undesired state drift was found related to this implementation and data access is in line with the administrator's intention and rules.
A stable and declarative system was created, regaining control over the data, even though the biggest limitation is a single physical machine.
